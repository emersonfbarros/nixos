{
  flake.modules.homeManager.keyring =
    { lib, ... }:
    {
      # pam_gnome_keyring can only unlock the collection named "login" at login
      # time, so it must also be the default collection that applications use
      # (Chrome/Chromium Safe Storage, gh tokens, ...). This is not managed as
      # an xdg.dataFile on purpose: the keyring daemon rewrites this file, so it
      # has to stay a writable file in $HOME rather than a read-only store symlink.
      home.activation.keyringDefaultAlias = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        keyrings="$HOME/.local/share/keyrings"
        if [ "$(cat "$keyrings/default" 2>/dev/null)" != "login" ]; then
          mkdir -p "$keyrings"
          printf 'login\n' > "$keyrings/default"
        fi
      '';
    };
}
