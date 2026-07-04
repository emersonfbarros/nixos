{ config, ... }:
{
  flake.modules.nixos.aggregated-core = {
    imports = [
      # If we move nixos core modules here, we reference them.
      # For now, we reference the existing ones to prevent breaking existing hosts.
      config.flake.modules.nixos.base-policy
      config.flake.modules.nixos.bootloader
      config.flake.modules.nixos.network
      config.flake.modules.nixos.system-services
      config.flake.modules.nixos.locale
      config.flake.modules.nixos.garbage-collector
    ];
  };

  flake.modules.homeManager.aggregated-core = {
    imports = [
      config.flake.modules.homeManager.core
      config.flake.modules.homeManager.session
    ];
  };
}
