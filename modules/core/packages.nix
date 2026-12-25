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
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      flakeRef = ''"$HOME/.dotfiles#${config.networking.hostName}"'';
    in
    {
      environment.systemPackages = commonPackages pkgs ++ [ pkgs.neovim ];

      # System-wide aliases for macOS (only Darwin-supported nh subcommands).
      # Uses lib.mkDefault so standalone macOS hosts work plug-and-play while
      # downstream overlays can redirect to their own flake target.
      environment.shellAliases = {
        rebuild = lib.mkDefault "nh darwin switch ${flakeRef}";
        rebuild-build = lib.mkDefault "nh darwin build ${flakeRef}";
        rebuild-dry = lib.mkDefault "nh darwin switch --dry ${flakeRef}";
        rebuild-update = lib.mkDefault "nh darwin switch --update ${flakeRef} && brew update && brew upgrade && brew upgrade --cask --greedy";
        nix-gc = lib.mkDefault "nh clean all --keep 5 --keep-since 7d && brew autoremove && brew cleanup --prune=all --scrub";
        nix-search = lib.mkDefault "nh search";
      };
    };
}
