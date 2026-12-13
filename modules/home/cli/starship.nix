{
  flake.modules.homeManager.starship =
    { config, lib, ... }:
    let
      colors = config.lib.stylix.colors.withHashtag;
    in
    {
      programs.starship = {
        enable = true;
        enableZshIntegration = true;

        validateFiles.config = true;

        settings = {
          add_newline = false;

          format = lib.concatStrings [
            "$username"
            "$hostname"
            "$directory"
            "$git_branch"
            "$git_state"
            "$git_status"
            "\${custom.gitparenthesis}"
            "\${custom.closebracket}"
            "$fill"
            "$golang"
            "$rust"
            "$nodejs"
            "$lua"
            "$python"
            "$nix_shell"
            "$cmd_duration"
            "$line_break"
            "$character"
          ];

          username = {
            show_always = true;
            format = ''[\[](fg:${colors.base02})$user[@](${colors.base08})'';
          };

          hostname = {
            format = "$hostname ";
            ssh_only = false;
          };

          directory = {
            format = "[($path)](${colors.base0D})";
            truncation_length = 3;
            truncation_symbol = "…/";
          };

          character = {
            format = "$symbol ";
            success_symbol = "[❯](${colors.base0B})";
            error_symbol = "[❯](${colors.base08})";
            vimcmd_symbol = "[❮](fg:${colors.base0C})";
          };

          git_branch = {
            format = " [](fg:${colors.base09})[\\(](fg:${colors.base08})[$branch](fg:${colors.base0E})";
          };

          git_status = {
            format = "$ahead_behind$all_status";
            ahead = " [↑$count](italic ${colors.base0B})";
            behind = " [↓$count](italic ${colors.base08})";
            diverged = " ↕\${ahead_count}\${behind_count}";
            conflicted = " [~$count](italic ${colors.base0E})";
            untracked = " [?$count](italic ${colors.base0A})";
            stashed = " [≡$count](italic ${colors.base03})";
            modified = " [!$count](italic fg:${colors.base0A})";
            staged = " [+$count](italic ${colors.base0C})";
            renamed = " [↪$count](italic ${colors.base0D})";
            deleted = " [✕$count](italic ${colors.base08})";
          };

          custom.gitparenthesis = {
            format = ''[\)](fg:${colors.base08})'';
            require_repo = true;
            when = true;
          };

          custom.closebracket = {
            format = ''[\]](fg:${colors.base02})'';
            when = true;
          };

          git_state = {
            format = ''\([$state( $progress_current/$progress_total)](fg:${colors.base06})\) '';
          };

          fill = {
            symbol = " ";
          };

          cmd_duration = {
            format = "[took $duration](${colors.base0A}) ";
          };

          # Language/toolchain modules. Colors are resolved from the stylix
          # scheme at eval time (see `colors` above), not hardcoded hex values.

          golang = {
            symbol = " ";
            style = "fg:${colors.base04}";
            format = "[$symbol($version )]($style)";
          };

          rust = {
            symbol = " ";
            style = "fg:${colors.base09}";
            format = "[$symbol($version )]($style)";
          };

          nodejs = {
            symbol = " ";
            style = "fg:${colors.base0B}";
            format = "[$symbol($version )]($style)";
          };

          lua = {
            symbol = "󰢱 ";
            style = "fg:${colors.base06}";
            format = "[$symbol($version )]($style)";
          };

          python = {
            symbol = " ";
            style = "fg:${colors.base0A}";
            format = "[$symbol($version )]($style)";
          };

          nix_shell = {
            symbol = "󱄅 ";
            style = "fg:${colors.base0C}";
            format = ''[$symbol$state( \($name\)) ]($style)'';
            pure_msg = "pure";
            impure_msg = "impure";
          };
        };
      };
    };
}
