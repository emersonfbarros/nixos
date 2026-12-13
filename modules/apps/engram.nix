{
  perSystem =
    { pkgs, ... }:
    let
      version = "3.7.2";
      sources = {
        aarch64-darwin = {
          arch = "darwin_arm64";
          sha256 = "f96e08db8f47ca49ebc034eba30e468db81eb56df98f9bf21a73366b510695e4";
        };
        x86_64-darwin = {
          arch = "darwin_amd64";
          sha256 = "d35623443a5d85e8f78338cda5d0bb73b2f7ec6217a57e4abb71904a3e0d6287";
        };
        x86_64-linux = {
          arch = "linux_amd64";
          sha256 = "8db9d5db1c1574b8b830aac4ffbe86c024014aed6b9a3f0406ac3361a152cdf0";
        };
        aarch64-linux = {
          arch = "linux_arm64";
          sha256 = "cdbbcb68d3e842d3e52e27edccef55e6fe98ce3cdbc90cd79894323b029efb50";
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
