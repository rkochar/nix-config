{ inputs, pkgs, ... }:

{
  environment.systemPackages = [
    inputs.vortex.packages.${pkgs.stdenv.hostPlatform.system}.vortex
  ];
}
