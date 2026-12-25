{
  flake.modules.homeManager.ssh =
    { lib, pkgs, ... }:
    {
      services.ssh-agent.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
      home.sessionVariables = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent";
      };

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
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            UseKeychain = "yes";
          };

          # GitHub-specific configuration
          "github.com" = {
            User = "git";
            IdentityFile = "~/.ssh/id_ed25519";
          };

          # Homelab server
          "ilias" = {
            HostName = "192.168.0.10";
            User = "emerson";
            IdentityFile = "~/.ssh/id_homelab";
            IdentitiesOnly = "yes";
          };
        };
      };
    };
}
