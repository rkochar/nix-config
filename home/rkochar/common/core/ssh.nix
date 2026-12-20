# FIXME(starter): adjust to you security requirements
{
config,
...
}:
{
    programs.ssh =
        {
            enable = true;
            enableDefaultConfig = false;

            settings."*" = {
                ForwardAgent = false;
                AddKeysToAgent = "no";
                Compression = false;
                ServerAliveInterval = 0;
                ServerAliveCountMax = 3;
                HashKnownHosts = false;
                UserKnownHostsFile = "~/.ssh/known_hosts";
                ControlMaster = "no";
                ControlPath = "~/.ssh/master-%r@%n:%p";
                ControlPersist = "no";
            };

            # controlMaster = "auto";
            # controlPath = "${config.home.homeDirectory}/.ssh/sockets/S.%r@%h:%p";
            # controlPersist = "20m";
            # # Avoids infinite hang if control socket connection interrupted. ex: vpn goes down/up
            # serverAliveCountMax = 3;
            # serverAliveInterval = 5; # 3 * 5s
            # hashKnownHosts = true;
            # addKeysToAgent = "yes";
        };
    # home.file = {
    #   ".ssh/config.d/.keep".text = "# Managed by Home Manager";
    #   ".ssh/sockets/.keep".text = "# Managed by Home Manager";
    # };
}
