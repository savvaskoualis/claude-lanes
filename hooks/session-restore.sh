#!/usr/bin/env bash
set -euo pipefail

# Resolve plugin root (script ships from $CLAUDE_PLUGIN_ROOT/hooks/)
# shellcheck disable=SC2034
PLUGIN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Resolve project root from Claude Code env
PROJECT_ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Bail silently if not in a claude-lanes project
[[ -f "$PROJECT_ROOT/.lanes/config.yaml" ]] || exit 0

# State dir for checkpoints + reports
STATE_DIR="$PROJECT_ROOT/.lanes/state"
mkdir -p "$STATE_DIR"

CHECKPOINT_DIR="$STATE_DIR/checkpoints"
BRANCH="$(git -C "$PROJECT_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
BRANCH_SAFE="${BRANCH//\//_}"
ROLLING_FILE="$CHECKPOINT_DIR/${BRANCH_SAFE}-rolling.json"

# If no checkpoint exists, exit silently.
if [[ ! -f "$ROLLING_FILE" ]]; then
  exit 0
fi

export ROLLING_FILE
python3 <<'PY'
import json, os
path = os.environ["ROLLING_FILE"]
with open(path, "r", encoding="utf-8") as f:
    body = f.read()

ctx = (
    "## Auto-restored from last session checkpoint\n\n"
    "Previous session's Stop / PreCompact / SessionEnd hook saved this "
    "snapshot. Use it as your starting context. When the user types "
    "`continue` (or anything implying resume), pick up from the "
    "state below and execute.\n\n"
    "---\n\n" + body
)

print(json.dumps({
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": ctx,
    }
}))
PY
