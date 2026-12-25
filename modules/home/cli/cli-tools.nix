{ self, ... }:
{
  flake.modules.homeManager.cli-tools =
    { pkgs, ... }:
    let
      selfPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      programs = {
        bat.enable = true;
        btop.enable = true;
        eza.enable = true;
        fd.enable = true;

        fzf = {
          enable = true;
          enableZshIntegration = true;
        };

        jq.enable = true;

        nushell = {
          enable = true;
          loadSessionVariables = false;
        };

        ripgrep.enable = true;

        zoxide = {
          enable = true;
          enableZshIntegration = true;
        };
      };

      home.packages = with pkgs; [
        gh
        just
        mise
        rtk
        uv
        selfPkgs.context-mode
        selfPkgs.cymbal
        selfPkgs.engram
      ];
    };
}
