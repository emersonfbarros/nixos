/**
 * Bridge script translating Antigravity CLI (`agy`) lifecycle hook payloads
 * to `context-mode` v2 (`context-mode hook --agent gemini`) and converting
 * responses back to `agy`'s strict camelCase protojson hook schemas.
 *
 * Adapted from https://gist.github.com/rmaureira/e27d766e1783c616c9f84d4ea8ccc2f2
 */
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const CONTEXT_MODE_BIN = process.env.CONTEXT_MODE_BIN ?? "context-mode";

const EVENT_MAP = {
  SessionStart: "SessionStart",
  PreInvocation: "BeforeAgent",
  PreToolUse: "BeforeTool",
  PostToolUse: "AfterTool",
};

const TOOL_MAP = {
  run_command: "run_shell_command",
  read_file: "read_file",
  view_file: "read_file",
  grep_search: "grep_search",
  web_fetch: "web_fetch",
  read_url_content: "web_fetch",
};

const cleanToolNames = (text) =>
  String(text ?? "").replace(/\bmcp_context-mode_(ctx_\w+)\b/g, "$1");

const emit = (obj) => process.stdout.write(JSON.stringify(obj) + "\n");

function mapToolInput(name, args = {}) {
  const out = args && typeof args === "object" ? { ...args } : {};
  if (name === "run_command" && typeof out.CommandLine === "string") {
    out.command = out.CommandLine;
  }
  if (name === "read_file" || name === "view_file") {
    const p =
      out.Path ?? out.AbsolutePath ?? out.FilePath ?? out.file_path ?? out.path;
    if (typeof p === "string") out.file_path = p;
    if (typeof out.StartLine === "number") out.offset = out.StartLine;
    if (typeof out.EndLine === "number") {
      out.limit =
        typeof out.StartLine === "number"
          ? Math.max(1, out.EndLine - out.StartLine + 1)
          : out.EndLine;
    }
  }
  if (name === "grep_search") {
    const q = out.Query ?? out.Pattern ?? out.pattern;
    if (typeof q === "string") out.pattern = q;
  }
  if (name === "web_fetch" || name === "read_url_content") {
    const u = out.Url ?? out.URL ?? out.url;
    if (typeof u === "string") out.url = u;
  }
  return out;
}

try {
  const raw = readFileSync(0, "utf8").trim();
  if (!raw) {
    emit({});
    process.exit(0);
  }
  const p = JSON.parse(raw);

  const event = p.hookEventName;
  const geminiEvent = EVENT_MAP[event];
  // PreInvocation fires before every model call in a turn; only forward turn start
  if (!geminiEvent || (event === "PreInvocation" && p.invocationNum !== 0)) {
    emit({});
    process.exit(0);
  }

  const mapped = {
    hook_event_name: geminiEvent,
    session_id: p.conversationId ?? "",
    cwd: p.cwd ?? p.workspacePaths?.[0] ?? process.cwd(),
  };

  if (event === "SessionStart") mapped.source = "startup";
  if (event === "PreInvocation") mapped.prompt = p.lastUserInput ?? "";
  if (event === "PreToolUse" || event === "PostToolUse") {
    const rawName = p.toolCall?.name ?? "";
    mapped.tool_name = TOOL_MAP[rawName] ?? rawName;
    mapped.tool_input = mapToolInput(rawName, p.toolCall?.args);
  }
  if (event === "PostToolUse") {
    mapped.tool_response = p.error ? { error: p.error } : "";
  }

  const stdout = execFileSync(CONTEXT_MODE_BIN, ["hook", "--agent", "gemini"], {
    input: JSON.stringify(mapped),
    encoding: "utf8",
    timeout: 4500,
    stdio: ["pipe", "pipe", "ignore"],
  }).trim();

  if (!stdout) {
    emit({});
    process.exit(0);
  }

  const res = JSON.parse(stdout);

  if (event === "PreToolUse" && res.decision === "deny") {
    emit({
      decision: "deny",
      reason: cleanToolNames(res.reason ?? "Blocked by context-mode"),
    });
  } else if (
    (event === "SessionStart" || event === "PreInvocation") &&
    res.hookSpecificOutput?.additionalContext
  ) {
    emit({
      injectSteps: [
        {
          systemMessage: {
            systemMessage: cleanToolNames(
              res.hookSpecificOutput.additionalContext,
            ),
          },
        },
      ],
    });
  } else {
    emit({});
  }
} catch {
  // Fail open so hook errors never block agy
  emit({});
}
