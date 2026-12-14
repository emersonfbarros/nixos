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
              hostname=''${1:-$(hostname -s)}
              if [ "$(uname -s)" = "Darwin" ]; then
                echo "=> Rebuilding macOS configuration '$hostname'"
                nh darwin switch ".#$hostname"
              else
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
