#!/usr/bin/env bash
set -euo pipefail

# Resolve plugin root (script ships from $CLAUDE_PLUGIN_ROOT/hooks/)
PLUGIN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Resolve project root from Claude Code env
PROJECT_ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Bail silently if not in a claude-lanes project
[[ -f "$PROJECT_ROOT/.lanes/config.yaml" ]] || exit 0

# State dir for checkpoints + reports
STATE_DIR="$PROJECT_ROOT/.lanes/state"
mkdir -p "$STATE_DIR"

LANE="$PLUGIN_ROOT/bin/lane"

if [[ ! -x "$LANE" ]]; then
  # bin/lane not present — skip silently.
  exit 0
fi

REPORT="$("$LANE" doctor --quiet 2>&1 || true)"
if [[ -z "$REPORT" ]]; then
  exit 0
fi

# If everything is OK (no WARN/ERR lines), keep the hook quiet.
if ! printf '%s' "$REPORT" | grep -qE '^(WARN|ERR )'; then
  exit 0
fi

# Strip ANSI colour codes so the captured report stays plain text.
REPORT_PLAIN="$(printf '%s' "$REPORT" | sed -E $'s/\x1b\\[[0-9;]*[a-zA-Z]//g')"

export REPORT_PLAIN
python3 <<'PY'
import json
import os

report = os.environ.get("REPORT_PLAIN", "").rstrip()

context = (
    "### Lane doctor — parallel-development state\n\n"
    "```\n" + report + "\n```\n\n"
    "Findings above were emitted by `bin/lane doctor` at session start. "
    "WARN lines suggest an action; ERR lines need attention before "
    "continuing other work. Use `bin/lane status` for the live dashboard, "
    "`bin/lane doctor` to re-run the audit."
)

payload = {
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": context,
    }
}
print(json.dumps(payload))
PY
