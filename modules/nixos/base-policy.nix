{
  flake.modules.nixos.base-policy = {
    nix.settings.experimental-features = [
      "flakes"
      "nix-command"
      "pipe-operators"
    ];
    environment.sessionVariables = {
      SUDOEDIT = "nvim";
    };
  };
}
