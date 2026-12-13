{ inputs, ... }:
{
  imports = [
    inputs.devshell.flakeModule
  ];

  perSystem =
    { pkgs, ... }:
    {
      devshells.default = {
        commands = [
          {
            name = "update";
            help = "Update flake.lock and commit";
            command = ''
              echo "=> Updating flake inputs"
              nix flake update

              git add flake.lock
              git commit -m "chore: update flake.lock"
            '';
          }
          {
            name = "rebuild";
            help = "Rebuild and switch system configuration";
            command = ''
              if [ "$(uname -s)" = "Darwin" ]; then
                echo "=> Rebuilding macOS configuration via ~/.config/nix-work#pro"
                nh darwin switch --update-input nixos "$HOME/.config/nix-work#pro"
              else
                hostname=''${1:-$(hostname)}
                echo "=> Rebuilding NixOS system '$hostname'"
                nh os switch ".#$hostname"
              fi
            '';
          }
          {
            name = "fmt";
            help = "Format all Nix files";
            command = ''
              nix fmt
            '';
          }
        ];

        packages = with pkgs; [
          nixfmt
          nil
        ];
      };
    };
}
