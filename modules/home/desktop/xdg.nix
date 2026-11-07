{
  flake.modules.homeManager.xdg =
    { pkgs, config, ... }:
    {
      xdg = {
        portal = {
          enable = true;
          xdgOpenUsePortal = true;

          config = {
            common = {
              default = [ "gtk" ];
            };
            sway = {
              default = [ "gtk" ];
              "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
              "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
            };
          };
          extraPortals = with pkgs; [
            xdg-desktop-portal-wlr
            xdg-desktop-portal-gtk
          ];
        };

        mime.enable = true;
        mimeApps = {
          enable = true;

          defaultApplications = {
            "x-scheme-handler/http" = "helium.desktop";
            "x-scheme-handler/https" = "helium.desktop";
            "text/html" = "helium.desktop";
            "x-scheme-handler/mailto" = "helium.desktop";
            "x-scheme-handler/webcal" = "helium.desktop";
            "image/png" = "swayimg.desktop";
            "image/jpeg" = "swayimg.desktop";
            "image/gif" = "swayimg.desktop";
            "image/svg" = "swayimg.desktop";
            "video/mp4" = "mpv.desktop";
            "video/x-matroska" = "mpv.desktop";
            "video/webm" = "mpv.desktop";
            "inode/directory" = "thunar.desktop";
            "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
          };
        };

        userDirs = {
          enable = true;
          createDirectories = true;
          setSessionVariables = true;
          music = "${config.home.homeDirectory}/Media/Music";
          videos = "${config.home.homeDirectory}/Media/Videos";
          pictures = "${config.home.homeDirectory}/Media/Pictures";
          templates = "${config.home.homeDirectory}/Templates";
          download = "${config.home.homeDirectory}/Downloads";
          documents = "${config.home.homeDirectory}/Documents";
          desktop = null;
          publicShare = null;
          extraConfig = {
            ORG = "${config.home.homeDirectory}/Org";
            REPOSITORIES = "${config.home.homeDirectory}/Repos";
            PODCAST = "${config.home.homeDirectory}/Media/Podcasts";
            BOOK = "${config.home.homeDirectory}/Media/Books";
            ARCHIVE = "${config.home.homeDirectory}/Archive";
          };
        };
      };
    };
}
