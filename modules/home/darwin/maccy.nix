{
  flake.modules.homeManager.maccy =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.maccy ];
    };
}
