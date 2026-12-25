{
  flake.modules.homeManager.langs =
    { pkgs, config, ... }:
    {
      home.packages = with pkgs; [
        bun
        # Keep aligned with unstablePkgs.nodejs_24 in modules/apps/pi.nix to avoid /bin/node buildEnv collisions
        nodejs_24
        python3
      ];

      programs.go = {
        enable = true;
        env = rec {
          GOPATH = config.home.homeDirectory + "/go";
          GOBIN = "${GOPATH}/bin";
        };
        telemetry.mode = "off";
      };
    };
}
