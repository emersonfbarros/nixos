{ inputs, ... }:
{
  flake.modules.homeManager.mdr =
    { pkgs, ... }:
    {
      home.packages = [
        inputs.mdr.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
