{ inputs, ... }:
let
  # Structural separation between cross-platform and macOS-only Homebrew lists.
  # All shared CLI tools are managed via Nix, so crossPlatformBrews stays empty.
  crossPlatformBrews = [ ];

  macosOnlyBrews = [ ];

  macosOnlyCasks = [
    "antigravity"
    "zen"
  ];
in
{
  flake.modules.darwin.homebrew =
    { config, ... }:
    {
      imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

      nix-homebrew = {
        enable = true;
        enableRosetta = true;
        user = config.system.primaryUser;
        mutableTaps = true;
        autoMigrate = true;
      };

      homebrew = {
        enable = true;
        enableZshIntegration = true;

        brews = crossPlatformBrews ++ macosOnlyBrews;
        casks = macosOnlyCasks;

        masApps = {
          "Bitwarden" = 1352778147;
          "WhatsApp" = 310633997;
        };

        # Keep everyday `rebuild` fast; updates happen explicitly via `rebuild-update`.
        # Destructive cleanup stays disabled until post-audit removals are verified.
        onActivation = {
          autoUpdate = false;
          upgrade = false;
          cleanup = "none";
        };
      };
    };
}
