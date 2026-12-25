{
  flake.modules.darwin.defaults = {
    system.defaults = {
      dock.autohide = true;
      finder.FXPreferredViewStyle = "clvm";
      finder.AppleShowAllExtensions = true;
      loginwindow.GuestEnabled = false;
      NSGlobalDomain.AppleInterfaceStyle = "Dark";
      NSGlobalDomain.KeyRepeat = 2;
    };
  };
}
