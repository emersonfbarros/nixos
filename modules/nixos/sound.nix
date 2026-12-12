{
  flake.modules.nixos.sound = {
    services.pulseaudio.enable = false;

    # rtkit is optional but recommended
    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      wireplumber = {
        enable = true;
        extraConfig = {
          "10-no-restore-profile" = {
            "wireplumber.settings" = {
              # Prevent stale/accidental profiles (e.g. pro-audio) from persisting across restarts
              "device.restore-profile" = false;
            };
          };
          "20-sof-ucm" = {
            "monitor.alsa.rules" = [
              {
                matches = [
                  {
                    "device.name" = "~alsa_card.*skl_hda_dsp.*";
                  }
                ];
                actions = {
                  update-props = {
                    "api.alsa.use-acp" = true;
                    "api.alsa.use-ucm" = true;
                  };
                };
              }
            ];
          };
        };
      };
    };
  };
}
