{ config, inputs, ... }:
let
  user = "emersonbarros";
in
{
  darwinHosts.pro = {
    system = "aarch64-darwin";
    unstable = true;
  };

  flake.modules.darwin.host_pro = {
    imports = [
      inputs.home-manager.darwinModules.home-manager
    ];

    system.primaryUser = user;
    users.users.${user}.home = "/Users/${user}";

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";

      users.${user} = {
        imports = [
          config.flake.modules.homeManager.aggregated-core
          config.flake.modules.homeManager.aggregated-darwin-desktop
          config.flake.modules.homeManager.tui-use
        ];

        home = {
          username = user;
          stateVersion = "26.05";
        };
      };
    };
  };
}
