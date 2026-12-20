---@module Foldtext
---Based on https://github.com/Wansmer/nvim-config/blob/63715e612bf7d36e3129955463906e79806cfecd/lua/modules/foldtext.lua#L1
---Based on https://www.reddit.com/r/neovim/comments/16sqyjz/finally_we_can_have_highlighted_folds/
---Updated with vim.treesitter._fold.foldtext()

-- Render a fold's opening line, hidden-line count and closing line.
local api, ts = vim.api, vim.treesitter

local function highlight_order(a, b)
  if a.priority ~= b.priority then
    return a.priority < b.priority
  end
  -- Paint outer ranges first, so nested captures win on equal priority.
  if a.width ~= b.width then
    return a.width > b.width
  end
  return a.order < b.order
end

local function append_line(out, buf, row, root, query, lang, trim_indent)
  local line = api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
  if not line then
    return
  end
  local first = trim_indent and ((line:find("%S") or (#line + 1)) - 1) or 0
  if first >= #line then
    return
  end

  -- Split at capture boundaries. Both Tree-sitter and string.sub count bytes,
  -- but Tree-sitter uses zero-based, end-exclusive columns.
  local changes = { [#line] = {} }
  local order = 0
  for id, node, meta in query:iter_captures(root, buf, row, row + 1) do
    local name = query.captures[id]
    if name and name:sub(1, 1) ~= "_" then
      meta = meta or {}
      local attrs = meta[id] or {}
      local range = ts.get_range(node, buf, attrs)
      local sr, sc, er, ec = range[1], range[2], range[4], range[5]
      local left = math.max(first, sr < row and 0 or sc)
      local right = math.min(#line, er > row and #line or ec)
      if sr <= row and er >= row and left < right then
        order = order + 1
        local span = {
          group = "@" .. name .. "." .. lang,
          priority = tonumber(meta.priority or attrs.priority) or vim.hl.priorities.treesitter,
          width = range[6] - range[3],
          order = order,
        }
        changes[left] = changes[left] or {}
        changes[right] = changes[right] or {}
        changes[left][span] = true
        changes[right][span] = false
      end
    end
  end

   local points = vim.tbl_keys(changes)
  table.sort(points)
  local active, pos = {}, first
  for _, col in ipairs(points) do
    if col > pos then
      local spans = vim.tbl_keys(active)
      table.sort(spans, highlight_order)
      local groups = {}
      for _, span in ipairs(spans) do
        groups[#groups + 1] = span.group
      end
      -- Include punctuation, unhighlighted text and the tail after the last capture.
      out[#out + 1] = { line:sub(pos + 1, col), #groups > 0 and groups or "Folded" }
    end
    for span, entering in pairs(changes[col]) do
      active[span] = entering or nil
    end
    pos = col
  end
end

local function render()
  local buf = api.nvim_get_current_buf()
  -- Avoid creating a parser when highlighting was skipped, including large files.
  if not vim.b[buf].ts_highlight then
    return
  end
  local parser = ts.get_parser(buf)
  if not parser then
    return
  end
  local lang = parser:lang()
  local query = ts.query.get(lang, "highlights")
  if not query then
    return
  end
  local trees = parser:parse()
  if not (trees and trees[1]) then
    return
  end

  local root = trees[1]:root()
  local first, last = vim.v.foldstart, vim.v.foldend
  local count = last - first
  local chunks = {}
  append_line(chunks, buf, first - 1, root, query, lang, false)
  chunks[#chunks + 1] = { " ", "FoldedIcon" }
  chunks[#chunks + 1] = { ("+%d %s"):format(count, count == 1 and "line" or "lines"), "FoldedText" }
  chunks[#chunks + 1] = { " ", "FoldedIcon" }
  if last > first then
    append_line(chunks, buf, last - 1, root, query, lang, true)
  end
  return chunks
end

-- Keep the existing require("treesitter.foldtext") interface. During redraw,
-- a transient parser or query failure should yield normal fold text.
function _G.HighlightedFoldtext()
  local ok, chunks = pcall(render)
  if ok and chunks then
    return chunks
  end
  return vim.fn.foldtext()
end

local function set_fold_hl()
  local nf = api.nvim_get_hl(0, { name = "NormalFloat", link = false })
  local comment = api.nvim_get_hl(0, { name = "Comment", link = false })
  api.nvim_set_hl(0, "FoldedIcon", { fg = nf.bg })
  api.nvim_set_hl(0, "FoldedText", { bg = nf.bg, fg = comment.fg, italic = true })
end

set_fold_hl()
api.nvim_create_autocmd("ColorScheme", {
  group = api.nvim_create_augroup("UserTreeSitterFoldText", { clear = true }),
  callback = set_fold_hl,
})

return "v:lua.HighlightedFoldtext()"
