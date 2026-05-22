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

BOARD="$PLUGIN_ROOT/bin/board"

if [[ ! -x "$BOARD" ]]; then
  exit 0
fi

# Call board --terse; non-fatal
REPORT="$("$BOARD" --terse 2>&1 || true)"
if [[ -z "$REPORT" ]]; then
  exit 0
fi

export REPORT
python3 <<'PY'
import json
import os

report = os.environ.get("REPORT", "").rstrip()

context = (
    "### Board — active lane summary at session start\n\n"
    "```\n" + report + "\n```\n\n"
    "Format: slug | branch | ↑↓main | dirty | last-commit\n"
    "Run `bin/board` for the full table when needed."
)

payload = {
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": context,
    }
}
print(json.dumps(payload))
PY
