{ config, ...}:
{
    # xdg.autostart.enable = true;

    services.gnome-keyring.enable = false;

    programs.keepassxc = {
        enable = true;
        autostart = false;  # Don't want to launch the application for Hyprland.

        settings = {
            FdoSecrets = {
                Enabled = true;
                UnlockBeforeSearch = true;
            };

            GUI = {
                ShowTrayIcon = true;
                MinimizeToTray = true;
                HidePasswords = true;
                AdvancedSettings = true;
            };

            SSHAgent = {
                Enabled = true;
            };

            Browser = {
                Enabled = true;
            };
        };
    };

    xdg.dataFile."dbus-1/services/org.freedesktop.secrets.service".text = ''
    [D-BUS Service]
    Name=org.freedesktop.secrets
    Exec=${config.programs.keepassxc.package}/bin/keepassxc --minimized
    '';
}
