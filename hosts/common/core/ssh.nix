{
  lib,
  pkgs,
  ...
}:
{
  programs.ssh = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    startAgent = true;
    enableAskPassword = true;
 };
}
