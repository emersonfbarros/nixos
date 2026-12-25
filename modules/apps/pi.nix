{ inputs, self, ... }:
{
  flake.modules.homeManager.pi =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      # Always pull unstable/flake AI CLI tools even on nixpkgs-stable hosts (ilias)
      unstablePkgs = inputs.nixpkgs.legacyPackages.${system};
      selfPkgs = self.packages.${system};

      mcpConfig = pkgs.writeText "pi-mcp-adapter.json" (
        builtins.toJSON {
          mcpServers = config.pi.mcpServers;
        }
      );

      declaredSettings = pkgs.writeText "pi-settings.json" (builtins.toJSON config.pi.settings);
    in
    {
      options.pi = {
        mcpServers = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = "MCP server entries merged into ~/.pi/agent/mcp-adapter.json.";
        };

        settings = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = "Declarative settings merged into writable ~/.pi/agent/settings.json.";
        };
      };

      config = {
        home.sessionVariables = {
          CYMBAL_NO_UPDATE_NOTIFIER = "1";
          PI_SKIP_VERSION_CHECK = "1";
          PI_TELEMETRY = "0";
        };

        home.packages = [
          (inputs.pi.packages.${system}.default.override {
            nodejs_22 = unstablePkgs.nodejs_24;
          })
          selfPkgs.engram
          selfPkgs.cymbal
          selfPkgs.context-mode
          unstablePkgs.just
          unstablePkgs.mise
          unstablePkgs.nodejs_24
          unstablePkgs.nushell
          unstablePkgs.rtk
          unstablePkgs.uv
        ];

        pi.mcpServers = {
          context-mode = {
            command = "context-mode";
          };
          engram = {
            args = [
              "mcp"
              "--tools=agent"
            ];
            command = "engram";
            directTools = false;
            lifecycle = "lazy";
          };
          nushell = {
            args = [ "--mcp" ];
            command = "nu";
            lifecycle = "lazy";
          };
        };

        pi.settings = {
          defaultModel = "gpt-5.6-terra";
          defaultProvider = "openai";
          defaultThinkingLevel = "high";
          extensions = [ "-builtin:mcp" ];
          observational-memory = {
            agentMaxTurns = 16;
            compactAfterTokens = 81000;
            compactAfterTokensMode = "ratio";
            compactAfterTokensRatio = 0.5;
            debugLog = false;
            model = {
              id = "deepseek-v4.1-flash-fast";
              provider = "opencode";
              thinking = "low";
            };
            observeAfterTokens = 10000;
            observationsPoolMaxTokens = 20000;
            observationsPoolTargetTokens = 10000;
            passive = false;
            reflectAfterTokens = 20000;
            showWorkerNotifications = true;
          };
          packages = [
            "npm:@plannotator/pi-extension"
            "npm:gentle-engram"
            "npm:pi-mcp-adapter"
            "npm:context-mode"
            "git:github.com/MasuRii/pi-rtk-optimizer"
            "git:github.com/elpapi42/pi-observational-memory"
            "git:github.com/elpapi42/pi-fork"
            "npm:pi-subagents"
            "npm:@juicesharp/rpiv-ask-user-question"
            "npm:pi-cymbal"
          ];
          theme = "dark";
        };

        # Static personal Pi configuration files (runtime state like auth.json and sessions/ stay unmanaged)
        home.file = {
          ".pi/agent/AGENTS.md".source = ./pi/AGENTS.md;
          ".pi/agent/mcp-adapter.json".source = mcpConfig;
          ".pi/agent/prompts/mem-checkpoint-continue.md".source = ./pi/prompts/mem-checkpoint-continue.md;
          ".pi/agent/prompts/mem-checkpoint-save.md".source = ./pi/prompts/mem-checkpoint-save.md;
          ".pi/agent/prompts/rewrite-prompt.md".source = ./pi/prompts/rewrite-prompt.md;
          ".pi/agent/skills/deep-web-research/SKILL.md".source = ./pi/skills/deep-web-research/SKILL.md;
          ".pi/agent/skills/deep-web-research/scripts/research.sh" = {
            source = ./pi/skills/deep-web-research/scripts/research.sh;
            executable = true;
          };
          ".pi/agent/extensions/pi-cymbal.json".source = ./pi/extensions/pi-cymbal.json;
          ".pi/agent/extensions/pi-rtk-optimizer/config.json".source =
            ./pi/extensions/pi-rtk-optimizer/config.json;
        };

        # Seed/merge writable ~/.pi/agent/settings.json while preserving Pi's runtime keys
        home.activation.piSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          $DRY_RUN_CMD mkdir -p "$HOME/.pi/agent"
          settings_file="$HOME/.pi/agent/settings.json"
          if [ ! -f "$settings_file" ] || [ -L "$settings_file" ]; then
            $DRY_RUN_CMD rm -f "$settings_file"
            $DRY_RUN_CMD cp "${declaredSettings}" "$settings_file"
            $DRY_RUN_CMD chmod 600 "$settings_file"
          else
            merged=$(${pkgs.jq}/bin/jq -s '(.[0] | del(.npmCommand)) * .[1]' "$settings_file" "${declaredSettings}")
            $DRY_RUN_CMD printf '%s\n' "$merged" > "$settings_file"
            $DRY_RUN_CMD chmod 600 "$settings_file"
          fi
        '';
      };
    };
}
