---
name: deep-web-research
description: Use when a question needs current information from the open web that one page fetch cannot settle - reconciling what several sources say, pinning down version-specific behaviour or breaking changes, checking an API or CLI against its live documentation, surveying libraries, prices, or release timelines, or any claim you will later need cited URLs to defend.
---

# Deep Web Research

Hands a research question to a headless `claude` or `agy` session. That session searches the web, opens primary sources, and writes a cited markdown report to a temp file. You read the file.

## When not to use this

| Situation | Use instead |
| --- | --- |
| You already know the URL | `ctx_*` fetch |
| One page answers it outright | `ctx_*` fetch |
| The answer is in this repo | `read` / `bash` grep |
| Stable knowledge, no recency risk | answer directly |

This costs minutes of wall clock. It earns that back only when the answer needs several sources cross-checked, or when being wrong about a version, flag, or signature would break code.

## Run it

```bash
~/.pi/agent/skills/deep-web-research/scripts/research.sh "<query>"
```

The last line of stdout is the report path. `read` it. Everything else goes to stderr.

The script blocks until the report is written. Measured on a moderately involved API question: `claude` at `standard` took ~8 min, `agy` ~2 min. If you set a timeout on your own bash call, keep it above `--timeout`.

| Option | Default | Use |
| --- | --- | --- |
| `--depth quick\|standard\|deep` | `standard` | match the model tier to the question |
| `--engine claude\|agy` | `claude` | `agy` when claude is rate-limited, or when speed beats depth |
| `--model <id>` | set by `--depth` | pin an exact model |
| `--timeout <s>` | `600` | raise for broad surveys |
| `--list-models` | | print the tier table and the engine's live roster |

## Choosing depth and engine

Depth picks the model tier. Set it from how much the answer has to weigh, not from how long the question is.

| `--depth` | `--engine claude` | `--engine agy` | Fits |
| --- | --- | --- | --- |
| `quick` | `haiku` | `gemini-3.6-flash-low` | one fact, one authoritative source |
| `standard` | `claude-sonnet-5` | `gemini-3.6-flash-high` | most research |
| `deep` | `opus` | `gemini-3.1-pro-high` | conflicting sources, subtle version behaviour, anything load-bearing |

`--engine claude` digs harder: it opens more primary sources and is franker about what it could not confirm. `--engine agy` returns in roughly a quarter of the time with a thinner source list and reports uncertainty less readily, so treat an `agy` report's silence as weaker evidence than a `claude` one's. Reach for `agy` when speed matters or claude is unavailable; stay on `claude` when being wrong is expensive.

`--model` overrides `--depth` when you need an exact id. `--list-models` prints what the chosen engine currently offers — Google models only for `agy`, since Claude models there are reached with `--engine claude` instead.

## Writing the query

The query is one paragraph with four parts, in this order. Name them.

1. **Ask** - the question, in one sentence.
2. **Context** - the versions, languages, platforms, or constraints that decide whether an answer is right or wrong here.
3. **Shape** - what a usable answer contains: the exact config keys, the migration steps, the maintenance status of each candidate.
4. **Bounds** - what to leave out, and how recent the sources must be.

```bash
~/.pi/agent/skills/deep-web-research/scripts/research.sh --depth deep \
  "Ask: how do I stream tool-call deltas from the Anthropic TypeScript SDK?
   Context: @anthropic-ai/sdk on Node 22, ESM, no framework.
   Shape: the exact event names in arrival order, the accumulator API if one
   exists, and a minimal working snippet.
   Bounds: current SDK only, ignore the deprecated completions API."
```

Being specific costs nothing here and is the whole difference between a report you can act on and one you have to re-run.

## Reading the report

Fixed sections, in order: front matter (`query`, `engine`, `generated`, `confidence`), `## ANSWER`, `## DETAIL`, `## SOURCES`, `## UNCERTAIN`, `## VERIFY`.

- Every claim carries a `[n]` that maps to a row in `## SOURCES`.
- `## UNCERTAIN` is where sources conflicted or nothing confirmed the point. Never promote those lines to fact.
- `## VERIFY` lists the URLs worth re-fetching. When the answer is load-bearing - you are about to write code against it, or tell the user something is true - fetch one of them with `ctx_*` and confirm before you commit to it.
- A `WARNING:` on stderr means the report broke its own contract. Read it before trusting its structure.

## When it fails

Non-zero exit means no report exists. stderr carries the diagnosis, the path to the captured stderr, and a hint. There is no automatic fallback: decide whether to retry with `--engine agy`, narrow the query, or raise `--timeout`.

## Common mistakes

| Mistake | Consequence |
| --- | --- |
| Passing a bare keyword instead of the four-part query | Generic report, wrong altitude, needs a re-run |
| Leaving `--depth standard` when the answer is load-bearing | A thinner source list on exactly the question that could not afford one |
| Reaching for `--depth deep` on a single-fact lookup | Minutes spent on something `quick` settles in well under one |
| Reusing an old report from `/tmp` | Reports expire after 7 days and the web moves; re-run |
| Quoting `## UNCERTAIN` lines as findings | You hand the user a guess dressed as a fact |
| Using this for a URL you already have | Minutes spent on what `ctx_*` does instantly |
