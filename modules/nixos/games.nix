# NVIDIA + Steam gaming configuration
# This should only be imported on hosts with NVIDIA GPU
{
  flake.modules.nixos.games =
    {
      config,
      pkgs,
      ...
    }:
    {
      hardware.graphics.enable32Bit = true;

      services.xserver.videoDrivers = [ "nvidia" ];

      # Optimus PRIME setup (proprietary module kept for Turing RTD3 support)
      hardware.nvidia = {
        modesetting.enable = true;
        powerManagement.enable = true;
        powerManagement.finegrained = true;
        open = false;
        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable;

        prime = {
          offload = {
            enable = true;
            enableOffloadCmd = true;
          };

          # integrated
          intelBusId = "PCI:0:2:0";
          # dedicated
          nvidiaBusId = "PCI:1:0:0";
        };
      };

      # Game launchers and helpers
      programs.steam = {
        enable = true;
        gamescopeSession.enable = true;
      };

      programs.gamemode.enable = true;

      environment.systemPackages = with pkgs; [
        mangohud
        protonup-ng # must run `protonup` command after installation
      ];

      environment.sessionVariables = {
        STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
      };
    };
}
