{ config, pkgs, ... }:
{

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  security.polkit.enable = true;

  # Hyprland manages ordinary keyboard input directly.
  # TODO: ibus should be gone when Gnome is taken out
  i18n.inputMethod.enable = false;
}
