{
  perSystem =
    { pkgs, ... }:
    let
      version = "2.2.21";
    in
    {
      packages.context-mode = pkgs.stdenvNoCC.mkDerivation {
        pname = "context-mode";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://registry.npmjs.org/context-mode/-/context-mode-${version}.tgz";
          hash = "sha256-KX0xX4cNL8L37m35/WQ+lhg1lByh3hrwj7rvXkOk6qk=";
        };

        sourceRoot = "package";

        nativeBuildInputs = [ pkgs.makeWrapper ];

        dontBuild = true;
        dontConfigure = true;

        installPhase = ''
          runHook preInstall
          mkdir -p "$out/lib/context-mode" "$out/bin"
          cp -r . "$out/lib/context-mode/"
          makeWrapper "${pkgs.nodejs_24}/bin/node" "$out/bin/context-mode" \
            --add-flags "$out/lib/context-mode/cli.mjs" \
            --prefix PATH : "${pkgs.lib.makeBinPath [ pkgs.nodejs_24 ]}"
          runHook postInstall
        '';

        meta = {
          description = "Context window optimization MCP server and plugin for AI coding agents";
          homepage = "https://github.com/mksglu/context-mode";
          mainProgram = "context-mode";
          platforms = pkgs.lib.platforms.unix;
        };
      };
    };
}
