# Cross-platform system-wide packages, nh helper, and OS-aware shell aliases
let
  commonPackages =
    pkgs: with pkgs; [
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
in
{
  flake.modules.nixos.packages =
    { config, pkgs, ... }:
    {
      environment.systemPackages = commonPackages pkgs;

      # Basic neovim for editing on all NixOS hosts
      programs.neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
      };

      # System-wide aliases for NixOS hosts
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

  flake.modules.darwin.packages =
    { pkgs, ... }:
    {
      environment.systemPackages = commonPackages pkgs ++ [ pkgs.neovim ];

      # System-wide aliases for macOS (only Darwin-supported nh subcommands)
      environment.shellAliases =
        let
          workRef = ''"$HOME/.config/nix-work#pro"'';
        in
        {
          rebuild = "nh darwin switch --update-input nixos ${workRef}";
          rebuild-build = "nh darwin build --update-input nixos ${workRef}";
          rebuild-dry = "nh darwin switch --dry --update-input nixos ${workRef}";
          rebuild-update = ''nix flake update --flake "$HOME/.dotfiles" && nh darwin switch --update ${workRef} && brew update && brew upgrade && brew upgrade --cask --greedy'';
          nix-gc = "nh clean all --keep 5 --keep-since 7d && brew autoremove && brew cleanup --prune=all --scrub";
          nix-search = "nh search";
        };
    };
}
