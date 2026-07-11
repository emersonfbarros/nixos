{
  flake.modules.nixos.users =
    { pkgs, ... }:
    {
      programs.zsh.enable = true;

      users = {
        mutableUsers = false;
        defaultUserShell = pkgs.zsh;

        users = {
          root = {
            isSystemUser = true;
            hashedPassword = "$6$8R3TN/2RhUtc4TZJ$StyoSgtBzrECKcTTmcF8PEp50VY92QTZ395kGtAP0IKJOQeQ/Pgeosh6LBOiLjbmPvo5wjK3uaYJ4/JpKb.PM0";
          };

          emerson = {
            isNormalUser = true;
            uid = 1000;
            extraGroups = [
              "networkmanager"
              "seat"
              "video"
              "wheel"
            ];
            hashedPassword = "$6$8R3TN/2RhUtc4TZJ$StyoSgtBzrECKcTTmcF8PEp50VY92QTZ395kGtAP0IKJOQeQ/Pgeosh6LBOiLjbmPvo5wjK3uaYJ4/JpKb.PM0";
          };
        };
      };
    };
}
