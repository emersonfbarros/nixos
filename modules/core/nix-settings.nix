# Cross-platform Nix daemon settings and automatic garbage collection
let
  commonNixSettings = {
    experimental-features = [
      "flakes"
      "nix-command"
      "pipe-operators"
    ];
  };
in
{
  flake.modules.nixos.base-policy = {
    nix.settings = commonNixSettings;
    environment.sessionVariables = {
      SUDOEDIT = "nvim";
    };
  };

  flake.modules.darwin.base-policy = {
    nix.settings = commonNixSettings;
    environment.variables = {
      SUDOEDIT = "nvim";
    };
  };

  flake.modules.nixos.garbage-collector = {
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  flake.modules.darwin.garbage-collector =
    { config, ... }:
    {
      nix.gc = {
        automatic = true;
        interval = [
          {
            Weekday = 7;
            Hour = 3;
            Minute = 0;
          }
        ];
        options = "--delete-older-than 15d";
      };

      # Homebrew refuses to run as root (which nix.gc runs under), so schedule
      # deep Homebrew GC as a user LaunchAgent on the same weekly cadence.
      launchd.user.agents.homebrew-gc = {
        script = ''
          if [ -x /opt/homebrew/bin/brew ]; then
            /opt/homebrew/bin/brew autoremove
            /opt/homebrew/bin/brew cleanup --prune=all --scrub
          fi
        '';
        serviceConfig = {
          Label = "org.nixos.homebrew-gc";
          StartCalendarInterval = [
            {
              Weekday = 7;
              Hour = 3;
              Minute = 15;
            }
          ];
          StandardOutPath = "/Users/${config.system.primaryUser}/Library/Logs/homebrew-gc.log";
          StandardErrorPath = "/Users/${config.system.primaryUser}/Library/Logs/homebrew-gc.err.log";
        };
      };
    };
}
