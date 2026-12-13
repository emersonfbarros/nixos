{
  flake.modules.homeManager.colima =
    { config, pkgs, ... }:
    let
      colimaHome = "${config.home.homeDirectory}/.colima";
    in
    {
      home.packages = with pkgs; [
        colima
        docker
        docker-buildx
        docker-compose
        docker-credential-helpers
      ];

      home.sessionVariables = {
        COLIMA_HOME = colimaHome;
        DOCKER_HOST = "unix://${colimaHome}/default/docker.sock";
      };
    };
}
