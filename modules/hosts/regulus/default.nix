{ config, inputs, ... }:
{
  nixosHosts.regulus = {
    unstable = true;
  };

  flake.modules.nixos.host_regulus = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      config.flake.modules.nixos.aggregated-core
      config.flake.modules.nixos.aggregated-desktop
      config.flake.modules.nixos.games
      config.flake.modules.nixos.workstation
      config.flake.modules.nixos.helium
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
          config.flake.modules.homeManager.tui-use
        ];
      };
    };
  };
}
