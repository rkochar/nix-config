{ pkgs, ... }:
{
  #imports = [ ./foo.nix ];

  home.packages = builtins.attrValues {
    inherit (pkgs)

      bazelisk
      bazel-buildtools
      bazel-gazelle
      ;
  };
}
