{ config, ... }:
{
  flake.modules.nixos.aggregated-desktop = {
    imports = [
      config.flake.modules.nixos.graphics
      config.flake.modules.nixos.sound
      config.flake.modules.nixos.bluetooth
    ];
  };

  flake.modules.homeManager.aggregated-desktop-common = {
    imports = with config.flake.modules.homeManager; [
      stylix
      cli-tools
      zsh
      starship
      git
      gpg
      ssh
      tmux-full
      kitty
      yazi
      obsidian
      htop
      extract
      kitab
      kiwindow
      selectfile
      v
      zt
      langs
      neovim-config
      mdr
      pi
      antigravity
    ];
  };

  flake.modules.homeManager.aggregated-desktop = {
    imports = with config.flake.modules.homeManager; [
      aggregated-desktop-common
      sway
      waybar
      tofi
      fuzzel
      mako
      swaync
      swaylock
      keyring
      gammastep
      xdg
      alacritty
      helium
      firefox
      mpv
      zathura
      vscode
      utils
      chmic
      chrb
      chspk
      tofi-power
      tofi-web-search
      yt
      build
    ];
  };

  flake.modules.homeManager.aggregated-darwin-desktop = {
    imports = with config.flake.modules.homeManager; [
      aggregated-desktop-common
      aerospace
      colima
      ghostty
      maccy
      syncthing
    ];
  };
}
