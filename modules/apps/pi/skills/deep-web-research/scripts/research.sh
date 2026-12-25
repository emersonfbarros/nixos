#!/usr/bin/env bash
# research.sh - run a headless web-research pass through claude-code or antigravity
# and save a citation-checked markdown report to a temp file.
#
# Portable: bash 3.2+, macOS (BSD userland) and Linux (GNU userland).
# No dependency on `timeout`/`gtimeout` - the watchdog is implemented inline.

set -euo pipefail

ENGINE="claude"
MODEL=""
DEPTH="standard"
LIST_MODELS="0"
TIMEOUT="600"
# ${TMPDIR} carries a trailing slash on macOS; strip it so paths stay clean.
TMPBASE="${TMPDIR:-/tmp}"
TMPBASE="${TMPBASE%/}"
OUT_DIR="${PI_RESEARCH_DIR:-${TMPBASE}/pi-research}"
RETENTION_DAYS="7"
QUERY=""

# Depth -> model. claude aliases track the latest of each tier; agy is
# restricted to Google's own models (run --list-models for the live roster).
CLAUDE_QUICK="haiku"          # resolves to claude-haiku-4-5
CLAUDE_STANDARD="claude-sonnet-5"
CLAUDE_DEEP="opus"            # resolves to claude-opus-5
AGY_QUICK="gemini-3.6-flash-low"
AGY_STANDARD="gemini-3.6-flash-high"
AGY_DEEP="gemini-3.1-pro-high"

usage() {
  cat <<'USAGE'
Usage:
  research.sh [options] "<research query>"
  research.sh [options] < query.txt

Options:
  --engine <claude|agy>  Research engine (default: claude)
  --depth <quick|standard|deep>
                         Match the model tier to the question (default: standard)
                           quick     claude haiku            / gemini-3.6-flash-low
                           standard  claude-sonnet-5         / gemini-3.6-flash-high
                           deep      claude opus             / gemini-3.1-pro-high
  --model <id>           Pin an exact model, overriding --depth
  --list-models          Show the depth table and the engine's model roster
  --timeout <seconds>    Hard wall-clock limit (default: 600)
  --out-dir <dir>        Output directory (default: $TMPDIR/pi-research)
  --keep-days <n>        Prune reports older than n days (default: 7)
  -h, --help             Show this help

Output:
  stdout  absolute path of the markdown report (single line, nothing else)
  stderr  progress, warnings, and failure diagnostics
  exit 0  report written; non-zero means no usable report exists
USAGE
}

log() { printf '%s\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --engine)     [ $# -ge 2 ] || die "--engine needs a value";     ENGINE="$2";         shift 2 ;;
    --depth)      [ $# -ge 2 ] || die "--depth needs a value";      DEPTH="$2";          shift 2 ;;
    --model)      [ $# -ge 2 ] || die "--model needs a value";      MODEL="$2";          shift 2 ;;
    --list-models) LIST_MODELS="1"; shift ;;
    --timeout)    [ $# -ge 2 ] || die "--timeout needs a value";    TIMEOUT="$2";        shift 2 ;;
    --out-dir)    [ $# -ge 2 ] || die "--out-dir needs a value";    OUT_DIR="$2";        shift 2 ;;
    --keep-days)  [ $# -ge 2 ] || die "--keep-days needs a value";  RETENTION_DAYS="$2"; shift 2 ;;
    -h|--help)    usage; exit 0 ;;
    --)           shift; QUERY="${QUERY}${QUERY:+ }$*"; break ;;
    -*)           die "unknown option: $1 (see --help)" ;;
    *)            QUERY="${QUERY}${QUERY:+ }$1"; shift ;;
  esac
done

case "$ENGINE" in
  claude|agy) ;;
  *) die "unknown engine: $ENGINE (expected 'claude' or 'agy')" ;;
esac
case "$DEPTH" in
  quick|standard|deep) ;;
  *) die "unknown depth: $DEPTH (expected 'quick', 'standard' or 'deep')" ;;
esac

BIN="$ENGINE"
command -v "$BIN" >/dev/null 2>&1 || die "'$BIN' is not on PATH - install it or pass --engine to switch"

# An explicit --model wins; otherwise depth picks the tier.
if [ -z "$MODEL" ]; then
  if [ "$ENGINE" = "claude" ]; then
    case "$DEPTH" in
      quick)    MODEL="$CLAUDE_QUICK" ;;
      standard) MODEL="$CLAUDE_STANDARD" ;;
      deep)     MODEL="$CLAUDE_DEEP" ;;
    esac
  else
    case "$DEPTH" in
      quick)    MODEL="$AGY_QUICK" ;;
      standard) MODEL="$AGY_STANDARD" ;;
      deep)     MODEL="$AGY_DEEP" ;;
    esac
  fi
fi

if [ "$LIST_MODELS" = "1" ]; then
  printf 'depth tiers for --engine %s:\n' "$ENGINE"
  if [ "$ENGINE" = "claude" ]; then
    printf '  quick     %s\n  standard  %s\n  deep      %s\n' \
      "$CLAUDE_QUICK" "$CLAUDE_STANDARD" "$CLAUDE_DEEP"
    printf '\nclaude accepts the tier aliases above, or a full id such as claude-sonnet-5.\n'
    printf 'Fable is deliberately not offered here.\n'
  else
    printf '  quick     %s\n  standard  %s\n  deep      %s\n' \
      "$AGY_QUICK" "$AGY_STANDARD" "$AGY_DEEP"
    printf '\nGoogle models currently offered by agy:\n'
    "$BIN" models 2>/dev/null | grep -i '^gemini' || printf '  (could not reach the agy models roster)\n'
    printf '\nNon-Google entries in that roster are out of scope for this skill:\n'
    printf 'use --engine claude to reach Claude models.\n'
  fi
  exit 0
fi

# Fall back to stdin when no query was passed as an argument.
if [ -z "$QUERY" ] && [ ! -t 0 ]; then
  QUERY="$(cat)"
fi

[ -n "$QUERY" ] || { usage >&2; die "no research query given"; }
case "$TIMEOUT" in
  ''|*[!0-9]*) die "--timeout must be a whole number of seconds" ;;
esac

mkdir -p "$OUT_DIR"

# Prune stale reports so /tmp does not grow without bound. Never fatal.
if [ "$RETENTION_DAYS" -gt 0 ] 2>/dev/null; then
  find "$OUT_DIR" -maxdepth 1 -type f \( -name '*.md' -o -name '*.err' \) \
    -mtime "+${RETENTION_DAYS}" -exec rm -f {} + 2>/dev/null || true
fi

# ---------------------------------------------------------------- naming ----
# Slug from the first words of the query: lowercase, alnum only, max 48 chars.
slug="$(printf '%s' "$QUERY" \
  | tr '[:upper:]' '[:lower:]' \
  | tr -c '[:alnum:]' '-' \
  | tr -s '-' \
  | cut -c1-48 \
  | sed -e 's/^-*//' -e 's/-*$//')"
[ -n "$slug" ] || slug="query"

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
iso_now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
today="$(date -u +%Y-%m-%d)"

base="${OUT_DIR}/${stamp}-${slug}"
# Collision guard for two runs inside the same second.
suffix=1
while [ -e "${base}.md" ]; do
  base="${OUT_DIR}/${stamp}-${slug}-${suffix}"
  suffix=$((suffix + 1))
done
REPORT="${base}.md"
ERRFILE="${base}.err"

WORKDIR="$(mktemp -d "${TMPBASE}/pi-research-run.XXXXXX")"
RAW="${WORKDIR}/raw.md"
PROMPT="${WORKDIR}/prompt.txt"
cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT INT TERM

# ---------------------------------------------------------------- prompt ----
# One composed prompt for both engines so the two produce the same document
# shape. claude takes it on stdin; agy takes it as an argv positional.
{
  cat <<PROMPT_HEAD
You are a web research engine invoked headlessly by another AI coding agent.
Your entire stdout is saved verbatim as a markdown file and read by that agent.
No human will ever read it. Optimise for machine parsing and for verifiability.

Today's date is ${today}. Treat your own training data as stale: anything
version-specific, priced, deprecated, or "current" must come from a page you
actually opened during this run.

RULES
- Search the web, then open the primary source: official docs, the project's
  own repository, release notes, changelogs, specifications, RFCs, or the
  source code itself. Prefer primary sources over blog posts and aggregators.
- Cite only URLs you actually opened. Never cite a search-results page, a
  shortened link, or a URL you reconstructed from memory.
- Quote code, signatures, config keys, CLI flags, and commands exactly as the
  source writes them. Do not paraphrase, modernise, or fix them.
- Where sources disagree or you could not confirm something, record it under
  UNCERTAIN. An acknowledged gap is useful; a plausible guess is a defect.
- Use web search and web fetch only. Do not read, write, or execute anything
  on the local filesystem.
- Emit the document and nothing else: no preamble, no account of your process,
  no closing remarks, no advice addressed to a reader. Do not wrap the document
  in a code fence.

OUTPUT FORMAT - emit exactly these sections, in this order, beginning with the
--- line:

---
query: <the research request restated on one line>
engine: ${ENGINE}/${MODEL}
generated: ${iso_now}
confidence: <high|medium|low>
---

## ANSWER
The direct answer as dense declarative lines, one claim per line, each ending
in its citation marker(s) [n]. No hedging, no restatement of the question.

## DETAIL
### <subtopic>
- <supporting fact> [n]
Verbatim code, signatures, config, and commands go in fenced blocks tagged with
their language, each followed by its [n]. Omit this whole section when ANSWER
already answers the request completely.

## SOURCES
| n | url | backs | retrieved |
|---|-----|-------|-----------|
| 1 | <full absolute url> | <which claims this supports> | <YYYY-MM-DD> |

Every [n] used above appears here exactly once, and every url is complete and
directly fetchable by another agent.

## UNCERTAIN
- <what stayed unresolved, or how sources conflicted> [n] vs [n]
Write "- none" when everything was confirmed.

## VERIFY
- <url> - <the specific thing worth re-checking there>
The one to three urls most worth re-fetching if the caller needs certainty.
Write "- none" when nothing needs it.

RESEARCH REQUEST
PROMPT_HEAD
  printf '%s\n' "$QUERY"
} > "$PROMPT"

# ------------------------------------------------------------------- run ----
log "engine=${ENGINE} depth=${DEPTH} model=${MODEL} timeout=${TIMEOUT}s"
log "researching: $(printf '%s' "$QUERY" | cut -c1-100)"

start_ts="$(date -u +%s)"

# The sub-CLI runs in a scratch cwd so it cannot pick up the caller's project
# context, settings, or git repo.
if [ "$ENGINE" = "claude" ]; then
  # claude reads the prompt from stdin: as a positional it gets swallowed by
  # the variadic --allowed-tools. Restricting tools to WebSearch/WebFetch also
  # denies it filesystem and shell access.
  ( cd "$WORKDIR" && "$BIN" -p \
      --model "$MODEL" \
      --allowed-tools WebSearch WebFetch \
      --strict-mcp-config \
      < "$PROMPT" > "$RAW" 2> "$ERRFILE" ) &
else
  # agy ignores stdin in print mode, so the prompt goes in as a positional.
  ( cd "$WORKDIR" && "$BIN" -p "$(cat "$PROMPT")" \
      --model "$MODEL" \
      --disable-slash-commands \
      --print-timeout "${TIMEOUT}s" \
      > "$RAW" 2> "$ERRFILE" ) &
fi
engine_pid=$!

# Portable watchdog: no timeout(1) on stock macOS.
(
  elapsed=0
  while [ "$elapsed" -lt "$TIMEOUT" ]; do
    sleep 1
    kill -0 "$engine_pid" 2>/dev/null || exit 0
    elapsed=$((elapsed + 1))
  done
  kill -TERM "$engine_pid" 2>/dev/null || true
  sleep 5
  kill -KILL "$engine_pid" 2>/dev/null || true
) &
watchdog_pid=$!

set +e
wait "$engine_pid"
rc=$?
set -e
kill "$watchdog_pid" 2>/dev/null || true
wait "$watchdog_pid" 2>/dev/null || true

elapsed_s=$(( $(date -u +%s) - start_ts ))

# ---------------------------------------------------------------- verdict ---
fail() {
  # Keep the stderr capture next to where the report would have been.
  printf 'ERROR: %s\n' "$1" >&2
  if [ -s "$ERRFILE" ]; then
    printf 'STDERR=%s\n' "$ERRFILE" >&2
    printf -- '--- last 15 lines ---\n' >&2
    tail -n 15 "$ERRFILE" >&2
  else
    rm -f "$ERRFILE"
  fi
  if [ "$ENGINE" = "claude" ]; then
    printf 'hint: retry with --engine agy, or check auth with: %s -p hi\n' "$BIN" >&2
  else
    printf 'hint: retry with --engine claude, or check auth with: %s -p hi\n' "$BIN" >&2
  fi
  exit 1
}

if [ "$rc" -ge 128 ]; then
  fail "${ENGINE} was killed after ${elapsed_s}s (timeout ${TIMEOUT}s, signal $((rc - 128))) - narrow the query or raise --timeout"
fi
[ "$rc" -eq 0 ] || fail "${ENGINE} exited ${rc} after ${elapsed_s}s"
[ -s "$RAW" ]   || fail "${ENGINE} exited 0 after ${elapsed_s}s but produced no output"

mv "$RAW" "$REPORT"
rm -f "$ERRFILE"

# Contract check. A deviation is a warning, not a failure: the prose may still
# be useful, and the caller should know not to trust the section layout.
missing=""
for section in '^## ANSWER' '^## SOURCES'; do
  grep -q "$section" "$REPORT" || missing="${missing} $(printf '%s' "$section" | sed 's/^\^//')"
done
[ -z "$missing" ] || log "WARNING: report is missing required section(s):${missing} - read it before relying on its structure"

grep -qE 'https?://' "$REPORT" || log "WARNING: report contains no URLs - treat every claim in it as unverified"

log "done in ${elapsed_s}s ($(wc -c < "$REPORT" | tr -d ' ') bytes)"
printf '%s\n' "$REPORT"
