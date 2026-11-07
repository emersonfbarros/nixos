{
  flake.modules.homeManager.opencode = _: {
    programs.opencode = {
      enable = true;
      settings = {
        plugin = [ "opencode-antigravity-auth@latest" ];

        autoshare = false;
        autoupdate = true;

        model = "google/antigravity-gemini-3-pro";
        small_model = "google/antigravity-gemini-3-flash";

        agent = {
          explore.model = "google/antigravity-gemini-3-flash";
          general.model = "google/antigravity-gemini-3-flash";
          title.model = "google/antigravity-gemini-3-flash";
          summary.model = "google/antigravity-gemini-3-flash";
          compaction.model = "google/antigravity-gemini-3-flash";
        };

        provider.google.models = {
          antigravity-gemini-3-pro = {
            name = "Gemini 3 Pro (Antigravity)";
            limit = {
              context = 1048576;
              output = 65535;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
            variants = {
              low = {
                thinkingLevel = "low";
              };
              high = {
                thinkingLevel = "high";
              };
            };
          };

          "antigravity-gemini-3.1-pro" = {
            name = "Gemini 3.1 Pro (Antigravity)";
            limit = {
              context = 1048576;
              output = 65535;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
            variants = {
              low = {
                thinkingLevel = "low";
              };
              high = {
                thinkingLevel = "high";
              };
            };
          };

          antigravity-gemini-3-flash = {
            name = "Gemini 3 Flash (Antigravity)";
            limit = {
              context = 1048576;
              output = 65536;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
            variants = {
              minimal = {
                thinkingLevel = "minimal";
              };
              low = {
                thinkingLevel = "low";
              };
              medium = {
                thinkingLevel = "medium";
              };
              high = {
                thinkingLevel = "high";
              };
            };
          };

          antigravity-claude-sonnet-4-6 = {
            name = "Claude Sonnet 4.6 (Antigravity)";
            limit = {
              context = 200000;
              output = 64000;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          antigravity-claude-opus-4-6-thinking = {
            name = "Claude Opus 4.6 Thinking (Antigravity)";
            limit = {
              context = 200000;
              output = 64000;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
            variants = {
              low = {
                thinkingConfig = {
                  thinkingBudget = 8192;
                };
              };
              max = {
                thinkingConfig = {
                  thinkingBudget = 32768;
                };
              };
            };
          };

          "gemini-2.5-flash" = {
            name = "Gemini 2.5 Flash (Gemini CLI)";
            limit = {
              context = 1048576;
              output = 65536;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          "gemini-2.5-pro" = {
            name = "Gemini 2.5 Pro (Gemini CLI)";
            limit = {
              context = 1048576;
              output = 65536;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          gemini-3-flash-preview = {
            name = "Gemini 3 Flash Preview (Gemini CLI)";
            limit = {
              context = 1048576;
              output = 65536;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          gemini-3-pro-preview = {
            name = "Gemini 3 Pro Preview (Gemini CLI)";
            limit = {
              context = 1048576;
              output = 65535;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          "gemini-3.1-pro-preview" = {
            name = "Gemini 3.1 Pro Preview (Gemini CLI)";
            limit = {
              context = 1048576;
              output = 65535;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          "gemini-3.1-pro-preview-customtools" = {
            name = "Gemini 3.1 Pro Preview Custom Tools (Gemini CLI)";
            limit = {
              context = 1048576;
              output = 65535;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          # antigravity-gemini-3-pro = {
          #   name = "Gemini 3 Pro (Antigravity)";
          #   limit = {
          #     context = 1048576;
          #     output = 65535;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          #   variants = {
          #     low = {
          #       thinkingLevel = "low";
          #     };
          #     high = {
          #       thinkingLevel = "high";
          #     };
          #   };
          # };
          #
          # antigravity-gemini-3-flash = {
          #   name = "Gemini 3 Flash (Antigravity)";
          #   limit = {
          #     context = 1048576;
          #     output = 65536;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          #   variants = {
          #     minimal = {
          #       thinkingLevel = "minimal";
          #     };
          #     low = {
          #       thinkingLevel = "low";
          #     };
          #     medium = {
          #       thinkingLevel = "medium";
          #     };
          #     high = {
          #       thinkingLevel = "high";
          #     };
          #   };
          # };

          antigravity-claude-sonnet-4-5 = {
            name = "Claude Sonnet 4.5 (Antigravity)";
            limit = {
              context = 200000;
              output = 64000;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
          };

          antigravity-claude-sonnet-4-5-thinking = {
            name = "Claude Sonnet 4.5 Thinking (Antigravity)";
            limit = {
              context = 200000;
              output = 64000;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
            variants = {
              low = {
                thinkingConfig = {
                  thinkingBudget = 8192;
                };
              };
              max = {
                thinkingConfig = {
                  thinkingBudget = 32768;
                };
              };
            };
          };

          antigravity-claude-opus-4-5-thinking = {
            name = "Claude Opus 4.5 Thinking (Antigravity)";
            limit = {
              context = 200000;
              output = 64000;
            };
            modalities = {
              input = [
                "text"
                "image"
                "pdf"
              ];
              output = [ "text" ];
            };
            variants = {
              low = {
                thinkingConfig = {
                  thinkingBudget = 8192;
                };
              };
              max = {
                thinkingConfig = {
                  thinkingBudget = 32768;
                };
              };
            };
          };

          # antigravity-claude-opus-4-6-thinking = {
          #   name = "Claude Opus 4.6 Thinking (Antigravity)";
          #   limit = {
          #     context = 200000;
          #     output = 64000;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          #   variants = {
          #     low = {
          #       thinkingConfig = {
          #         thinkingBudget = 8192;
          #       };
          #     };
          #     max = {
          #       thinkingConfig = {
          #         thinkingBudget = 32768;
          #       };
          #     };
          #   };
          # };

          # "gemini-2.5-flash" = {
          #   name = "Gemini 2.5 Flash (Gemini CLI)";
          #   limit = {
          #     context = 1048576;
          #     output = 65536;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          # };

          # "gemini-2.5-pro" = {
          #   name = "Gemini 2.5 Pro (Gemini CLI)";
          #   limit = {
          #     context = 1048576;
          #     output = 65536;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          # };
          #
          # gemini-3-flash-preview = {
          #   name = "Gemini 3 Flash Preview (Gemini CLI)";
          #   limit = {
          #     context = 1048576;
          #     output = 65536;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          # };
          #
          # gemini-3-pro-preview = {
          #   name = "Gemini 3 Pro Preview (Gemini CLI)";
          #   limit = {
          #     context = 1048576;
          #     output = 65535;
          #   };
          #   modalities = {
          #     input = [
          #       "text"
          #       "image"
          #       "pdf"
          #     ];
          #     output = [ "text" ];
          #   };
          # };
        };
      };

      skills = {
        brainstorm = ''
          ---
          name: brainstorm
          description: Use when generating options or clarifying a build/fix request—pull constraints from the user, list varied approaches, then narrow with them to pick a plan. For code reviews, use briefly to confirm expectations, then hand off to the agent flow.
          ---

          # Brainstorm

          ## Overview
          Generate many concise options first, then converge with the user. Favor breadth, then prune to what fits scope, time, and constraints.

          ## When to Use
          - Any build/fix request that lacks explicit constraints (scope, stack, perf, deadlines).
          - User asks for ideas, approaches, pros/cons, or “what are my options?”
          - Early in a task to choose direction or unblock.
          - When stuck or tunneling on one solution.
          - **Before a code/PR review:** confirm expectations (depth, checks to run) then proceed with the agent default review flow.

          ## Core Pattern (Diverge → Converge)
          1) Clarify must-haves/constraints in 1–3 bullets (time, stack, budget, risk).  
          2) Diverge: list 5–10 varied options (mix quick wins, bold bets, hybrids). One line each.  
          3) Cluster and trim: group similar items, drop weak/out-of-scope ones.  
          4) Select 1–3 candidates with rationale (impact vs effort vs risk).  
          5) Ask for a pick or permission to detail the top choice.  
          6) If chosen, expand into a concrete next-step plan (3–6 steps, timeboxed).

          ## Tips
          - Keep options short; avoid over-detailing during divergence.
          - Include at least one low-risk/fast path and one higher-upside path.
          - Call out key trade-offs (time, complexity, reliability).
          - If info is missing, state assumptions and invite corrections.
          - Avoid anchoring: shuffle or avoid numbering during divergence; number only when converging.

          ## Quick Reference
          - Start: “What constraints or must-haves should I respect? (time/budget/stack/risk)”
          - Diverge: bullet 5–10 options, 1 line each.
          - Converge: pick 1–3 best with why; ask which to pursue.
          - Expand: provide next steps for the chosen option.

          ## Red Flags
          - Only one idea offered (no divergence).
          - Options are near-identical or all high-risk.
          - Deep detail before the user chooses a direction.
          - Ignoring stated constraints or assumptions. 
        '';
      };
    };

  };
}
