{
config,
...
}:
{
    # xdg.autostart.enable = true;

    programs.keepassxc =
        {
            enable = true;
            autostart = false;  # Don't want to launch the application for Hyprland.
        };
}
