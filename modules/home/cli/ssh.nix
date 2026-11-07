{
  flake.modules.homeManager.ssh = {
    services.ssh-agent.enable = true;
    home.sessionVariables.SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent";

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        # Default configuration for all hosts
        "*" = {
          AddKeysToAgent = "yes";
          Compression = false;
          ControlMaster = "no";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
          ForwardAgent = false;
          HashKnownHosts = false;
          ServerAliveCountMax = 3;
          ServerAliveInterval = 0;
          UserKnownHostsFile = "~/.ssh/known_hosts";
        };

        # GitHub-specific configuration
        "github.com" = {
          User = "git";
          IdentityFile = "~/.ssh/id_ed25519";
        };
      };
    };

  };
}
