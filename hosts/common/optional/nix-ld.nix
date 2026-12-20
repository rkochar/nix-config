{ config, pkgs, ... }:
{

  # https://nix.dev/guides/faq#how-to-run-non-nix-executables
  programs.nix-ld = {
    enable = true;
  };
}
