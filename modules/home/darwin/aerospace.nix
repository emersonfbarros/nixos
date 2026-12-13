{
  flake.modules.homeManager.aerospace = {
    programs.aerospace = {
      enable = true;
      launchd.enable = true;

      settings = {
        config-version = 2;
        start-at-login = true;
        accordion-padding = 8;
        on-focus-changed = [
          "move-mouse window-lazy-center"
        ];
        automatically-unhide-macos-hidden-apps = true;
        persistent-workspaces = [
          "1"
          "2"
          "3"
          "4"
          "5"
          "6"
          "7"
          "8"
          "9"
        ];

        gaps = {
          inner = {
            horizontal = 2;
            vertical = 2;
          };
          outer = {
            bottom = 2;
            left = 2;
            right = 2;
            top = 2;
          };
        };

        mode.main.binding = {
          # Launch applications
          "alt-enter" = "exec-and-forget open -na kitty";
          "alt-b" = ''exec-and-forget open -a "Zen"'';

          # Window management
          "alt-slash" = "layout tiles horizontal vertical";
          "alt-comma" = "layout accordion horizontal vertical";
          "alt-f" = "fullscreen";

          # Focus movement
          "alt-h" = "focus left";
          "alt-j" = "focus down";
          "alt-k" = "focus up";
          "alt-l" = "focus right";

          # Window movement
          "alt-shift-h" = "move left";
          "alt-shift-j" = "move down";
          "alt-shift-k" = "move up";
          "alt-shift-l" = "move right";

          # Resize windows
          "alt-shift-minus" = "resize smart -50";
          "alt-shift-equal" = "resize smart +50";

          # Workspace management
          "alt-1" = "workspace 1";
          "alt-2" = "workspace 2";
          "alt-3" = "workspace 3";
          "alt-4" = "workspace 4";
          "alt-5" = "workspace 5";
          "alt-6" = "workspace 6";
          "alt-7" = "workspace 7";
          "alt-8" = "workspace 8";
          "alt-9" = "workspace 9";

          # Move windows to workspaces
          "alt-shift-1" = "move-node-to-workspace 1";
          "alt-shift-2" = "move-node-to-workspace 2";
          "alt-shift-3" = "move-node-to-workspace 3";
          "alt-shift-4" = "move-node-to-workspace 4";
          "alt-shift-5" = "move-node-to-workspace 5";
          "alt-shift-6" = "move-node-to-workspace 6";
          "alt-shift-7" = "move-node-to-workspace 7";
          "alt-shift-8" = "move-node-to-workspace 8";
          "alt-shift-9" = "move-node-to-workspace 9";

          # Workspace navigation
          "alt-tab" = "workspace-back-and-forth";
        };
      };
    };
  };
}
