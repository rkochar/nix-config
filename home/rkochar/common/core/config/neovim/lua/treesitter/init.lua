-- Lua module: treesitter. Nix supplies the parsers and queries via withAllGrammars.
local api, ts = vim.api, vim.treesitter
local max_bytes = 100 * 1024
local indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

local function too_large(buf)
  local name = api.nvim_buf_get_name(buf)
  local stat = name ~= "" and vim.uv.fs_stat(name)
  if stat and stat.size > max_bytes then
    return true
  end
  -- Also handle a new or unsaved buffer with no matching file on disk.
  return api.nvim_buf_get_offset(buf, api.nvim_buf_line_count(buf)) > max_bytes
end

local function configure(event)
  local buf = event.buf
  local bo = vim.bo[buf]
  if bo.buftype ~= "" or bo.filetype == "" then
    return
  end

  -- Check size before trying to load a parser. A filetype plugin may have
  -- already enabled highlighting for a built-in language.
  if too_large(buf) then
    ts.stop(buf)
    if bo.indentexpr == indentexpr then
      bo.indentexpr = ""
    end
    return
  end

  -- Neovim resolves the buffer's filetype to a parser language (e.g. sh -> bash).
  -- On Neovim 0.12 a missing parser returns nil and an error message.
  local parser = ts.get_parser(buf)
  if not parser then
    return
  end

  local lang = parser:lang()
  if ts.query.get(lang, "highlights") then
    if not vim.b[buf].ts_highlight then
      ts.start(buf, lang)
    end
    -- Preserve the requested additional Vim regex highlighting.
    bo.syntax = "ON"
  end

  -- Keep the filetype's own indentation if it has no Tree-sitter indent query.
  if ts.query.get(lang, "indents") then

vim.opt.foldcolumn = "auto"
    bo.indentexpr = indentexpr
  end
end

api.nvim_create_autocmd("FileType", {
  group = api.nvim_create_augroup("UserTreeSitterSetup", { clear = true }),
  callback = configure,
  desc = "Enable Tree-sitter highlighting and indentation for supported files",
})

-- vim.opt.foldcolumn = "auto:[1-3]"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldminlines = 1
vim.opt.foldenable = true  -- see zi (map)
vim.opt.foldmethod = 'expr'

-- TODO: (inverse) fold on match
-- " https://stackoverflow.com/a/58514774/12555857
-- nnoremap <leader>F :setlocal foldexpr=(getline(v:lnum)=~@/)?0:1 foldmethod=expr foldlevel=0 foldcolumn=2 foldminlines=0<CR><CR>
-- nnoremap <leader>f :setlocal foldexpr=(getline(v:lnum)=~@/)?1:0 foldmethod=expr foldlevel=0 foldcolumn=2 foldminlines=0<CR><CR>

-- https://github.com/nvim-treesitter/nvim-treesitter/tree/main?tab=readme-ov-file#folds
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
-- vim.opt.foldtext = "v:lua.vim.treesitter.foldtext()"
-- https://www.reddit.com/r/neovim/comments/16xz3q9/treesitter_highlighted_folds_are_now_in_neovim/
vim.opt.foldtext = require('treesitter.foldtext')


-- Standard neovim config --
vim.opt.smartindent = false  -- let treesitter figure out indents
vim.opt.autoindent = false   -- let treesitter figure out indents

-- :h gq for formatting with movements
vim.keymap.set('n', '<leader>i', 'gg=G', {desc = 'Indent file', remap = false})
