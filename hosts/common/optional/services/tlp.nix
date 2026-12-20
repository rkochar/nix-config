{ lib, ... }:
{
  services = {
    power-profiles-daemon = {
      enable = lib.mkForce false;  # TODO: cleanup. tlp is better for laptop
    };

    tlp = {
      enable = true;
      settings = {
        START_CHARGE_THRESH_BAT0 = 40;
        STOP_CHARGE_THRESH_BAT0 = 80;
      };
    };

    upower = {
      enable = lib.mkForce false;
    };
  };
}
