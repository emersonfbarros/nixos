## Extensions

### pi-cymbal (primary for local code navigation)

Use the native `cymbal_*` tools first for indexed local code — before `bash`, `grep`, `find`, `read`, or `ctx_*`. (The session reminder shows CLI syntax; call the matching `cymbal_*` tool directly instead.)

| Need | Tool |
| --- | --- |
| Orient in repo / indexed files | `cymbal_structure`, `cymbal_map` (`names: true` for file inventory) |
| Find symbol / regex text | `cymbal_search` (`text: true` for regex grep; Go regex, prefix `(?i)` for case-insensitive) |
| File symbol map before reading | `cymbal_outline` |
| Read symbol / file / range | `cymbal_show` (accepts `Parent.child` and `file:L1-L2`) |
| One-call understanding | `cymbal_investigate` or `cymbal_context` (pick one, not both) |
| Call graph / impact / impls | `cymbal_trace` (down), `cymbal_impact` (up), `cymbal_refs`, `cymbal_impls`, `cymbal_importers` |
| Diff risk & test selection | `cymbal_changed`, `cymbal_diff`, `cymbal_affected_tests` |
| Index (stale or non-Git only) | `cymbal_index` |

Rules:
- Pass **bare names** to `cymbal_refs`, `cymbal_impact`, `cymbal_trace`, and `cymbal_impls` (`Run`, not `Worker.Run`); qualified names work only in `cymbal_show`.
- Batch related lookups in one call when supported (`queries`, `targets`, etc.).
- `cymbal_affected_tests` reads unstaged changes by default — after `git add`, pass `staged: true` or `base: "HEAD"`. It is advisory; on `status: "partial"` or `"unavailable"`, also run the full suite.
- For `cymbal_investigate` with `format: "json"`, read `results.results[]` for both single and batch calls.
- A zero count (`total_callers: 0`, `ref_count: 0`, `implementor_count: 0`) is a real answer; on `status: "partial"`, read `diagnostics` for missing symbols. Check `edges_truncated` and `conflicted_files` before treating impact as complete.
- Do **not** call `cymbal_index` routinely — Git repos auto-index. Use it only if stale, requested, or once on a non-Git workspace root.
- Fall back to `grep`/`find`/`read` for non-code files (markdown, JSON, logs, config), unindexed/non-Git directories, exact filesystem globs, or direct reads when you already know the path and line range.

### context-mode is active

Use `ctx_*` tools for large command output, web/log processing, and non-indexed text analysis — do **not** use them in place of `cymbal_*` for local code symbol navigation. Follow the extension's routing rules for everything else.

### pi-subagents

When I ask for delegation, call `subagents_enable` first, then `subagent`; do not substitute direct execution.
