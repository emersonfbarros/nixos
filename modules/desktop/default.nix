{ config, ... }:
{
  flake.modules.nixos.aggregated-desktop = {
    imports = [
      config.flake.modules.nixos.graphics
      config.flake.modules.nixos.sound
      config.flake.modules.nixos.bluetooth
    ];
  };

  flake.modules.homeManager.aggregated-desktop = {
    imports = with config.flake.modules.homeManager; [
      stylix
      cli-tools
      zsh
      starship
      git
      gpg
      ssh
      tmux-full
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
      kitty
      alacritty
      helium
      firefox
      mpv
      zathura
      yazi
      obsidian
      vscode
      htop
      utils
      chmic
      chrb
      chspk
      extract
      kitab
      kiwindow
      selectfile
      tofi-power
      tofi-web-search
      v
      yt
      zt
      build
      langs
      neovim-config
    ];
  };
}
