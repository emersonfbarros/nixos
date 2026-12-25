{ config, lib, self, ... }:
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

    # Workaround for gfxstream 0.1.2 failing to build on Darwin with clang 23
    # (-Wincompatible-pointer-types is now an error by default). Remove once
    # nixpkgs patches or upgrades gfxstream past 0.1.2.
    nixpkgs.overlays = [
      (
        _final: prev:
        lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
          gfxstream = prev.gfxstream.overrideAttrs (
            old:
            lib.optionalAttrs (old.version == "0.1.2") {
              postPatch = (old.postPatch or "") + ''
                substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
                  --replace-fail "IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;" "IOSurfaceRef surface = (IOSurfaceRef)iosurface;"
              '';
            }
          );
        }
      )
    ];

    programs.zsh.enable = true;
    security.pam.services.sudo_local.touchIdAuth = true;
    system.configurationRevision = self.rev or self.dirtyRev or null;
    system.stateVersion = 6;
  };
}
