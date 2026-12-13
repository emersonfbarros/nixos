{ config, self, ... }:
{
  flake.modules.darwin.core = {
    imports = with config.flake.modules.darwin; [
      base-policy
      packages
      garbage-collector
      defaults
      homebrew
      fonts
    ];

    programs.zsh.enable = true;
    security.pam.services.sudo_local.touchIdAuth = true;
    system.configurationRevision = self.rev or self.dirtyRev or null;
    system.stateVersion = 6;
  };
}
