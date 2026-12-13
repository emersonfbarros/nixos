# System-wide packages for all NixOS hosts (including servers)
{
  flake.modules.nixos.packages =
    { config, pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # Core CLI tools
        fd
        git
        ripgrep
        tmux
        tree

        # File management
        unzip
        wget
        zip

        # System monitoring
        btop

        # Nix helper
        nh
      ];

      # Basic neovim for editing on all hosts
      programs.neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
      };

      # System-wide aliases available to all shells (bash, zsh) on all hosts
      environment.shellAliases =
        let
          flakeRef = ''"$HOME/.dotfiles#${config.networking.hostName}"'';
        in
        {
          rebuild = "nh os switch ${flakeRef}";
          rebuild-test = "nh os test ${flakeRef}";
          rebuild-boot = "nh os boot ${flakeRef}";
          rebuild-dry = "nh os switch --dry ${flakeRef}";
          rebuild-update = "nh os switch --update ${flakeRef}";
          nix-gc = "nh clean all --keep 5 --keep-since 7d";
          nix-gens = "nh os info";
          nix-rollback = "nh os rollback";
          nix-search = "nh search";
        };
    };
}
