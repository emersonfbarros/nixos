{
  config,
  inputs,
  lib,
  ...
}:
{
  nixosHosts.ilias = {
    unstable = false;
  };

  flake.modules.nixos.host_ilias = {
    imports = [
      inputs.home-manager-stable.nixosModules.home-manager
    ]
    ++ (with config.flake.modules.nixos; [
      graphics
      media-server
      neovim-minimal
      pihole
      podman
      sound
      ssh
    ]);

    # Override core locale settings to use US layout
    console.keyMap = lib.mkForce "us";
    services = {
      xserver.xkb.layout = lib.mkForce "us";

      openssh.settings.PasswordAuthentication = lib.mkForce false;
      openssh.settings.KbdInteractiveAuthentication = lib.mkForce false;
    };

    users.users.emerson.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM5FQeVPeBuUwXCFm8t5UwDN8a9lDeE3+K9h2zGpFoTT homelab"
    ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";

      users.emerson = {
        imports = [
          config.flake.modules.homeManager.core
          config.flake.modules.homeManager.pi
        ];
      };
    };
  };
}
