{
  flake.modules.homeManager.neovim-config =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      nvimConfigRepo = "https://github.com/emersonfbarros/config.nvim";
      nvimConfigPath = "${config.home.homeDirectory}/Repos/personal/config.nvim";
    in
    {
      home.packages =
        with pkgs;
        [
          neovim
          ripgrep
          tree-sitter
          nixd
          nixfmt
          fd
          unzip
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.gcc
          pkgs.wl-clipboard
        ];

      home.sessionVariables.EDITOR = "nvim";
      home.shellAliases = {
        vi = "nvim";
        vim = "nvim";
      };

      # Activation script to clone the repository if it doesn't exist
      home.activation.cloneNvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -d "${nvimConfigPath}" ]; then
          echo "Cloning Neovim configuration..."
          # Create parent directory if it doesn't exist
          mkdir -p $(dirname "${nvimConfigPath}")
          GIT_CONFIG_GLOBAL=/dev/null ${pkgs.git}/bin/git clone ${nvimConfigRepo} "${nvimConfigPath}"
        fi
      '';

      # Symlink the external configuration
      home.file.".config/nvim/" = {
        source = config.lib.file.mkOutOfStoreSymlink nvimConfigPath;
        recursive = true;
      };
    };
}
