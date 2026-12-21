{
  flake.modules.homeManager.kitty =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kittySessionizer = pkgs.writeShellApplication {
        name = "kitty-sessionizer";
        runtimeInputs = with pkgs; [
          fd
          fzf
          jq
          kitty
        ];
        text = ''
          sessions_dir="$HOME/.config/kitty/sessions"
          mkdir -p "$sessions_dir"

          ls_json="$(kitten @ ls 2>/dev/null || printf '[]')"

          active_sessions="$(
            printf '%s\n' "$ls_json" | jq -r '
              [.[].tabs[] | ([.windows[].session_name | select(. != "")] | unique)[]]
              | group_by(.)
              | map("[active]\t\(.[0])\t(\(length) \(if length == 1 then "tab" else "tabs" end))\t")
              | .[]
            ' 2>/dev/null || true
          )"

          unnamed_tabs="$(
            printf '%s\n' "$ls_json" | jq -r '
              .[].tabs[]
              | select((.windows | length) > 0 and all(.windows[]; .session_name == ""))
              | .id as $id
              | (([.windows[] | select(.title != "sessions") | .title] | first) // .title | gsub("[\t\n\r]+"; " ") | if . == "" then "tab \($id)" else . end) as $title
              | "[unnamed]\t\($title)\t(no session)\t\($id)"
            ' 2>/dev/null || true
          )"

          active_names="$(printf '%s\n' "$active_sessions" | awk -F '\t' 'NF >= 2 { print $2 }')"

          list_entries() {
            local f name d
            local search_dirs=()

            if [[ -n "$active_sessions" ]]; then
              printf '%s\n' "$active_sessions"
            fi

            if [[ -n "$unnamed_tabs" ]]; then
              printf '%s\n' "$unnamed_tabs"
            fi

            for f in "$sessions_dir"/*.kitty-session; do
              [[ -e "$f" ]] || continue
              name="$(basename "$f" .kitty-session)"
              if [[ $'\n'"$active_names"$'\n' != *$'\n'"$name"$'\n'* ]]; then
                printf '[saved]\t%s\t\t\n' "$name"
              fi
            done

            if [[ -d "$HOME/.dotfiles" ]]; then
              printf '[dir]\t~/.dotfiles\t\t\n'
            fi

            for d in "$HOME/Repos/personal" "$HOME/Repos/work" "$HOME/.config"; do
              [[ -d "$d" ]] && search_dirs+=("$d")
            done
            if (( ''${#search_dirs[@]} > 0 )); then
              fd --exact-depth 1 --type d --color never --hidden . "''${search_dirs[@]}" \
                | sed "s|^$HOME|~|" \
                | awk '{ printf "[dir]\t%s\t\t\n", $0 }'
            fi
          }

          selected="$(
            list_entries | fzf --delimiter=$'\t' --with-nth=1,2,3 --height=100% --layout=reverse --border=rounded --prompt='session> ' || true
          )"

          [[ -z "$selected" ]] && exit 0

          IFS=$'\t' read -r kind target _ tab_id <<< "$selected"

          case "$kind" in
            "[active]" | "[saved]")
              session_file="$sessions_dir/''${target}.kitty-session"
              if [[ -f "$session_file" ]]; then
                kitten @ action "goto_session \"$session_file\""
              else
                kitten @ action "goto_session \"$target\""
              fi
              ;;
            "[unnamed]")
              kitten @ focus-tab --match "id:$tab_id"
              ;;
            "[dir]")
              dir="''${target/#\~/$HOME}"
              if [[ "$dir" == "$HOME" ]]; then
                session_name="home"
              else
                session_name="$(basename "$dir" | tr '. ' '__')"
              fi
              session_file="$sessions_dir/''${session_name}.kitty-session"
              if [[ ! -f "$session_file" ]]; then
                printf 'cd %s\nlaunch\n' "$dir" > "$session_file"
              fi
              kitten @ action "goto_session \"$session_file\""
              ;;
          esac
        '';
      };
    in
    {
      programs.kitty = {
        enable = true;

        settings = {
          allow_remote_control = "no";
          enabled_layouts = "tall,stack";
          startup_session = "sessions/main.kitty-session";

          # Native top tab bar scoped to the active session
          tab_bar_edge = "top";
          tab_bar_style = "powerline";
          tab_powerline_style = "slanted";
          tab_bar_min_tabs = 1;
          tab_bar_filter = "session:.";
          active_tab_font_style = "bold";
          tab_title_template = "\"{fmt.fg.color3}{'[' + session_name + '] ' if index == 1 and session_name else ''}{fmt.fg.tab}{index}:{title}{' [' + str(num_windows) + ']' if layout_name == 'stack' and num_windows > 1 else ''}{bell_symbol}{activity_symbol}\"";

          scrollback_lines = 10000;
          scrollback_pager_history_size = 10;
          strip_trailing_spaces = "smart";

          cursor_blink_interval = "0.6";
          cursor_trail = 5;
          enable_audio_bell = false;
        };

        shellIntegration = {
          mode = "no-cursor";
          enableZshIntegration = true;
        };

        keybindings = {
          # Sessions (tmux-like project grouping)
          "kitty_mod+s>s" =
            ''launch --type=overlay --allow-remote-control --title="sessions" ${kittySessionizer}/bin/kitty-sessionizer'';
          "kitty_mod+s>a" = "goto_session --active-only";
          "kitty_mod+s>o" = "goto_session ~/.config/kitty/sessions";
          "kitty_mod+s>l" = "goto_session -1";
          "kitty_mod+s>w" =
            "save_as_session --save-only --match=session:. --base-dir=~/.config/kitty/sessions .";
          "kitty_mod+s>e" = "save_as_session --match=session:. --base-dir=~/.config/kitty/sessions .";
          "kitty_mod+s>x" = "close_session .";
          "kitty_mod+s>shift+x" = "close_session";

          # Tabs (scoped to the active session)
          "kitty_mod+t" = "launch --type=tab --cwd=current --add-to-session=.";
          "kitty_mod+n" = "set_tab_title";
          "kitty_mod+1" = "goto_tab 1";
          "kitty_mod+2" = "goto_tab 2";
          "kitty_mod+3" = "goto_tab 3";
          "kitty_mod+4" = "goto_tab 4";
          "kitty_mod+5" = "goto_tab 5";
          "kitty_mod+6" = "goto_tab 6";
          "kitty_mod+7" = "goto_tab 7";
          "kitty_mod+8" = "goto_tab 8";
          "kitty_mod+9" = "goto_tab 9";
          "kitty_mod+0" = "goto_tab -1";

          # Windows / splits
          "kitty_mod+enter" = "launch --cwd=current --add-to-session=.";
          "kitty_mod+z" = "toggle_layout stack";
          "kitty_mod+h" = "neighboring_window left";
          "kitty_mod+j" = "neighboring_window down";
          "kitty_mod+k" = "neighboring_window up";
          "kitty_mod+l" = "neighboring_window right";

          # Scrollback & clipboard
          "f1" = "launch --type=overlay --stdin-source=@screen_scrollback nvim -R -c 'normal G' -";
          "ctrl+alt+v" = "paste_from_selection";
          "shift+page_up" = "scroll_page_up";
          "shift+page_down" = "scroll_page_down";

          # Font size
          "ctrl+equal" = "change_font_size all +2.0";
          "ctrl+minus" = "change_font_size all -2.0";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          "cmd+t" = "launch --type=tab --cwd=current --add-to-session=.";
          "cmd+enter" = "launch --cwd=current --add-to-session=.";
          "cmd+1" = "goto_tab 1";
          "cmd+2" = "goto_tab 2";
          "cmd+3" = "goto_tab 3";
          "cmd+4" = "goto_tab 4";
          "cmd+5" = "goto_tab 5";
          "cmd+6" = "goto_tab 6";
          "cmd+7" = "goto_tab 7";
          "cmd+8" = "goto_tab 8";
          "cmd+9" = "goto_tab 9";
        };
      };

      home.activation.initKittyMainSession = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        session_file="${config.xdg.configHome}/kitty/sessions/main.kitty-session"
        if [ ! -e "$session_file" ]; then
          mkdir -p "$(dirname "$session_file")"
          printf '# Default startup session\nlaunch\n' > "$session_file"
        fi
      '';
    };
}
