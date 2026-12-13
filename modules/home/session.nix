{
  flake.modules.homeManager.session =
    { lib, pkgs, ... }:
    {
      home.sessionVariables = {
        COLORTERM = "truecolor";
        EDITOR = "nvim";
        MANPAGER = "nvim +Man!";
        PAGER = "bat --plain";
        TERMINAL = "kitty";
        VISUAL = "nvim";
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        BROWSER = "helium";
        IMAGE = "swayimg";
        NIXOS_OZONE_WL = "1";
        OPENER = "xdg-open";
        READER = "zathura";
        VIDEO = "mpv";
        WM = "sway";
      };
    };
}
