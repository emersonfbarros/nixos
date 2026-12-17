{
  perSystem =
    { pkgs, ... }:
    let
      version = "3.8.0";
      sources = {
        aarch64-darwin = {
          arch = "darwin_arm64";
          sha256 = "2de91724207d8db7dbcc7aee17def5d601e13e47b08472f4cd4973047643dc15";
        };
        x86_64-darwin = {
          arch = "darwin_amd64";
          sha256 = "071f251b347b9ae16f41f01be37571ebaa8d1edc8909a66114af79dbfc925d56";
        };
        x86_64-linux = {
          arch = "linux_amd64";
          sha256 = "e2150199005ebb5b8177eae293497f5e9e798891b31e1a10d1ac5c68e0a57738";
        };
        aarch64-linux = {
          arch = "linux_arm64";
          sha256 = "adb1ddc2d89e02d15df55618f40f44cc1d919614ce9b06f0db2194afbff6230a";
        };
      };
      platform =
        sources.${pkgs.stdenv.hostPlatform.system}
          or (throw "engram: unsupported system ${pkgs.stdenv.hostPlatform.system}");
    in
    {
      packages.engram = pkgs.stdenvNoCC.mkDerivation {
        pname = "engram";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/Gentleman-Programming/engram/releases/download/v${version}/engram_${version}_${platform.arch}.tar.gz";
          inherit (platform) sha256;
        };

        sourceRoot = ".";

        installPhase = ''
          runHook preInstall
          install -Dm755 engram "$out/bin/engram"
          runHook postInstall
        '';

        meta = {
          description = "Persistent memory system for AI coding agents";
          homepage = "https://github.com/Gentleman-Programming/engram";
          license = pkgs.lib.licenses.mit;
          mainProgram = "engram";
          platforms = builtins.attrNames sources;
        };
      };
    };
}
