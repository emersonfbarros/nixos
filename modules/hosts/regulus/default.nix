{ config, inputs, ... }:
{
  nixosHosts.regulus = {
    unstable = true;
  };

  flake.modules.nixos.host_regulus = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.stylix.nixosModules.stylix

      # Aggregated buckets replacing explicit lists
      config.flake.modules.nixos.aggregated-core
      config.flake.modules.nixos.aggregated-desktop
      config.flake.modules.nixos.games
      config.flake.modules.nixos.workstation
    ];

    # Regulus specific hardware paths
    environment.pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;

      users.emerson = {
        imports = [
          config.flake.modules.homeManager.aggregated-core
          config.flake.modules.homeManager.aggregated-desktop
        ];
      };
    };
  };
}
