{ inputs, self, ... }:
{
  flake.modules.homeManager.antigravity =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      agPkgs = inputs.antigravity-nix.packages.${system};
      selfPkgs = self.packages.${system};
      homeDir = config.home.homeDirectory;

      cymbalSessionStart = pkgs.writeShellScript "cymbal-session-start" ''
        set -euo pipefail

        export CYMBAL_NO_UPDATE_NOTIFIER=1
        msg="$("${selfPkgs.cymbal}/bin/cymbal" hook remind --format=text 2>/dev/null || true)"
        if [ -z "$msg" ]; then
          printf '{}\n'
          exit 0
        fi

        "${pkgs.jq}/bin/jq" -n --arg msg "$msg" '{injectSteps: [{systemMessage: {systemMessage: $msg}}]}'
      '';

      cymbalPreToolNudge = pkgs.writeShellScript "cymbal-pre-tool-nudge" ''
        set -euo pipefail

        input="$(cat)"
        cmd="$(printf '%s' "$input" | "${pkgs.jq}/bin/jq" -r '.toolCall.args.CommandLine // empty')"
        if [ -z "$cmd" ]; then
          printf '{"decision":"allow"}\n'
          exit 0
        fi

        nudge="$(
          "${pkgs.jq}/bin/jq" -n --arg cmd "$cmd" '{tool_name: "Bash", tool_input: {command: $cmd}}' \
            | "${selfPkgs.cymbal}/bin/cymbal" hook nudge --format=json 2>/dev/null \
            || true
        )"

        if [ -z "$nudge" ]; then
          printf '{"decision":"allow"}\n'
          exit 0
        fi

        reason="$(printf '%s' "$nudge" | "${pkgs.jq}/bin/jq" -r '
          if (.suggest // "") == "" then empty
          else "Cymbal suggests: \(.suggest)" + (if (.why // "") != "" then " — \(.why)" else "" end)
          end
        ')"

        if [ -z "$reason" ]; then
          printf '{"decision":"allow"}\n'
          exit 0
        fi

        "${pkgs.jq}/bin/jq" -n --arg reason "$reason" '{decision: "allow", reason: $reason}'
      '';

      contextModeHook = pkgs.writeShellScript "context-mode-agy-hook" ''
        set -euo pipefail

        export CONTEXT_MODE_BIN="${selfPkgs.context-mode}/bin/context-mode"
        exec "${pkgs.nodejs_24}/bin/node" "${./antigravity/hooks/context-mode-agy-hook.mjs}" "$@"
      '';

      skillsConfig = pkgs.writeText "antigravity-skills.json" (
        builtins.toJSON {
          entries = [
            { path = "${homeDir}/.agents/skills"; }
          ];
        }
      );

      mcpConfig = pkgs.writeText "antigravity-mcp-config.json" (
        builtins.toJSON {
          mcpServers = {
            context-mode = {
              command = "context-mode";
              args = [
                "server"
                "--agent"
                "gemini"
              ];
            };
            engram = {
              command = "engram";
              args = [
                "mcp"
                "--tools=agent"
              ];
            };
          };
        }
      );

      # PreToolUse ordering on run_command:
      # 1. Cymbal nudge runs before RTK because cymbal hook nudge does not
      #    recognize commands after RTK rewrites them (e.g. `rg` -> `rtk rg`).
      # 2. context-mode runs before RTK so shell guards see the raw command.
      # 3. RTK rewrites remaining allowed commands last.
      hooksConfig = pkgs.writeText "antigravity-hooks.json" (
        builtins.toJSON {
          cymbal-context-mode-rtk = {
            SessionStart = [
              {
                type = "command";
                command = "${homeDir}/.gemini/config/hooks/cymbal-session-start.sh";
                timeout = 5;
              }
              {
                type = "command";
                command = "${homeDir}/.gemini/config/hooks/context-mode-agy-hook.sh";
                timeout = 5;
              }
            ];
            PreInvocation = [
              {
                type = "command";
                command = "${homeDir}/.gemini/config/hooks/context-mode-agy-hook.sh";
                timeout = 5;
              }
            ];
            PreToolUse = [
              {
                matcher = "run_command";
                hooks = [
                  {
                    type = "command";
                    command = "${homeDir}/.gemini/config/hooks/cymbal-pre-tool-nudge.sh";
                    timeout = 5;
                  }
                  {
                    type = "command";
                    command = "${homeDir}/.gemini/config/hooks/context-mode-agy-hook.sh";
                    timeout = 5;
                  }
                  {
                    type = "command";
                    command = "${pkgs.rtk}/bin/rtk hook antigravity";
                    timeout = 5;
                  }
                ];
              }
              {
                matcher = "read_file|view_file|grep_search|web_fetch|read_url_content";
                hooks = [
                  {
                    type = "command";
                    command = "${homeDir}/.gemini/config/hooks/context-mode-agy-hook.sh";
                    timeout = 5;
                  }
                ];
              }
            ];
            PostToolUse = [
              {
                matcher = "";
                hooks = [
                  {
                    type = "command";
                    command = "${homeDir}/.gemini/config/hooks/context-mode-agy-hook.sh";
                    timeout = 5;
                  }
                ];
              }
            ];
          };
        }
      );

      declaredSettings = pkgs.writeText "antigravity-settings.json" (
        builtins.toJSON {
          model = "Gemini Helium (High)";
          usageIndicators = [
            "context"
            "quota"
            "reset"
          ];
          permissions = {
            allow = [
              "mcp(engram/mem_context)"
              "mcp(engram/mem_save)"
              "mcp(engram/mem_session_summary)"
              "mcp(engram/mem_judge)"
              "mcp(engram/mem_search)"
              "command(git log)"
              "command(git status)"
              "command(git diff)"
              "command(git branch)"
            ];
          };
        }
      );
    in
    {
      home.sessionVariables = {
        CYMBAL_NO_UPDATE_NOTIFIER = "1";
        AGY_CLI_DISABLE_AUTO_UPDATE = "true";
      };

      # On Linux (regulus), install both the Antigravity 2.0 base app and CLI (agy).
      # On macOS (pro), install CLI (agy) via Nix; Antigravity.app is managed by Homebrew cask.
      home.packages = [
        agPkgs.google-antigravity-cli
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        agPkgs.google-antigravity
      ];

      home.file = {
        ".gemini/config/skills.json".source = skillsConfig;
        ".gemini/config/mcp_config.json".source = mcpConfig;
        ".gemini/config/hooks.json".source = hooksConfig;
        ".gemini/config/hooks/cymbal-session-start.sh" = {
          source = cymbalSessionStart;
          executable = true;
        };
        ".gemini/config/hooks/cymbal-pre-tool-nudge.sh" = {
          source = cymbalPreToolNudge;
          executable = true;
        };
        ".gemini/config/hooks/context-mode-agy-hook.sh" = {
          source = contextModeHook;
          executable = true;
        };
        ".gemini/config/rules/AGENTS.md".source = ./antigravity/rules/AGENTS.md;
      };

      # Seed/merge writable ~/.gemini/antigravity-cli/settings.json while preserving
      # runtime keys (trustedWorkspaces, allowNonWorkspaceAccess, statusLine, and
      # interactive permissions.allow grants).
      home.activation.antigravitySettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        $DRY_RUN_CMD mkdir -p "$HOME/.gemini/antigravity-cli"
        settings_file="$HOME/.gemini/antigravity-cli/settings.json"
        if [ ! -f "$settings_file" ] || [ -L "$settings_file" ]; then
          $DRY_RUN_CMD rm -f "$settings_file"
          $DRY_RUN_CMD cp "${declaredSettings}" "$settings_file"
          $DRY_RUN_CMD chmod 600 "$settings_file"
        else
          merged=$(${pkgs.jq}/bin/jq -s '
            (.[0] * (.[1] | del(.permissions)))
            * {
                permissions: (
                  ((.[0].permissions // {}) * ((.[1].permissions // {}) | del(.allow)))
                  * {
                      allow: (((.[0].permissions.allow // []) + (.[1].permissions.allow // [])) | unique)
                    }
                )
              }
          ' "$settings_file" "${declaredSettings}")
          $DRY_RUN_CMD printf '%s\n' "$merged" > "$settings_file"
          $DRY_RUN_CMD chmod 600 "$settings_file"
        fi
      '';
    };
}
