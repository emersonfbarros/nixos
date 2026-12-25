{
  perSystem =
    { pkgs, ... }:
    let
      version = "0.19.0";
      sources = {
        aarch64-darwin = {
          arch = "darwin_arm64";
          sha256 = "afdeaba23284d877a4d73f336a2a58a472707e7c35371e1620bb017afd5a185d";
        };
        x86_64-darwin = {
          arch = "darwin_x86_64";
          sha256 = "292c8e0f1cee6e816f9deb2db8016a6be22607d665f349a38fcc4759655201db";
        };
        x86_64-linux = {
          arch = "linux_x86_64";
          sha256 = "6399624c516cf19b1eca2101e0eb5847eb9552babffad83e69aa895f7418f7f0";
        };
        aarch64-linux = {
          arch = "linux_arm64";
          sha256 = "d5ee124e37c90f8d83d6a56cee50c0da079991bd32d7b47286a08f3ee3bdf85a";
        };
      };
      platform =
        sources.${pkgs.stdenv.hostPlatform.system}
          or (throw "cymbal: unsupported system ${pkgs.stdenv.hostPlatform.system}");
    in
    {
      packages.cymbal = pkgs.stdenv.mkDerivation {
        pname = "cymbal";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/1broseidon/cymbal/releases/download/v${version}/cymbal_v${version}_${platform.arch}.tar.gz";
          inherit (platform) sha256;
        };

        sourceRoot = ".";

        nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.autoPatchelfHook
        ];

        buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.stdenv.cc.cc.lib
        ];

        dontBuild = true;
        dontConfigure = true;

        installPhase = ''
          runHook preInstall
          install -Dm755 cymbal "$out/bin/cymbal"
          runHook postInstall
        '';

        meta = {
          description = "Language-agnostic code navigation CLI powered by tree-sitter";
          homepage = "https://github.com/1broseidon/cymbal";
          license = pkgs.lib.licenses.mit;
          mainProgram = "cymbal";
          platforms = builtins.attrNames sources;
        };
      };
    };
}
