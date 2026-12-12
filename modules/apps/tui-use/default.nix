{ inputs, self, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.tui-use = pkgs.buildNpmPackage {
        pname = "tui-use";
        version = "0.1.18";
        src = inputs.tui-use;

        npmDepsHash = "sha256-3XL34vA1ISKG/x1qpXwOoOZjXhxcSfttWPzXmLu4cxY=";

        postPatch = ''
          cp ${./package-lock.json} package-lock.json
        '';

        nativeBuildInputs = [
          pkgs.python3
          pkgs.pkg-config
        ];

        env.npm_config_build_from_source = "true";

        meta = {
          description = "TUI automation for AI agents — like BrowserUse, but for the terminal";
          homepage = "https://github.com/onesuper/tui-use";
          license = pkgs.lib.licenses.mit;
          mainProgram = "tui-use";
        };
      };
    };

  flake.modules.homeManager.tui-use =
    { pkgs, ... }:
    {
      home.packages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.tui-use
      ];
    };
}
