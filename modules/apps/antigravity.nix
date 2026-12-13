{ inputs, ... }:
{
  flake.modules.homeManager.antigravity =
    { lib, pkgs, ... }:
    let
      agPkgs = inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      # On Linux (regulus), install both the Antigravity 2.0 base app and CLI (agy).
      # On macOS (pro), install CLI (agy) via Nix; Antigravity.app is managed by Homebrew cask.
      home.packages = [
        agPkgs.google-antigravity-cli
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        agPkgs.google-antigravity
      ];
    };
}
