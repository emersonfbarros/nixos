## Tool Precedence

- **Code navigation (`cymbal`)**: Start with `cymbal` (`structure`, `search`, `investigate` / `context`, `show`, `outline`, `impact`, `trace`, `impls`, `refs`, `changed`, `affected-tests`) for indexed code before `rg`, `grep`, `find`, or whole-file reads. Do not run `cymbal index` manually in Git repos.
- **Shell compaction (`rtk`)**: `run_command` is automatically rewritten by `rtk hook antigravity`. Use `rtk proxy <cmd>` only when raw unfiltered output is required for debugging.
- **Heavy output / non-indexed processing (`ctx_*`)**: Use `ctx_*` tools (`context-mode` MCP) for large command output, logs, and web/text analysis — not in place of `cymbal` for local code symbols.
