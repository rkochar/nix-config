{ pkgs, ... }:
{
  # https://wiki.nixos.org/wiki/PipeWire
  security.rtkit.enable = true;

  services = {
    pulseaudio.enable = false;

    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      wireplumber.enable = true;
      jack.enable = false;  # deprecated for introducing impurity. See wiki and https://discourse.nixos.org/t/confusing-errors-suggestions/29473
    };
  };

  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      playerctl # cli utility and lib for controlling media players
      # pamixer # cli pulseaudio sound mixer
      ;
  };
}
