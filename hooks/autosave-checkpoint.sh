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

EVENT="${1:-stop}"
CHECKPOINT_DIR="$STATE_DIR/checkpoints"
mkdir -p "$CHECKPOINT_DIR"

BRANCH="$(git -C "$PROJECT_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
BRANCH_SAFE="${BRANCH//\//_}"
ROLLING_FILE="$CHECKPOINT_DIR/${BRANCH_SAFE}-rolling.json"
LAST_FULL_MARKER="$CHECKPOINT_DIR/.last-auto-full"

NOW=$(date +%s)
TS_ISO=$(date -u +%Y-%m-%dT%H:%M:%SZ)
TS_FILE=$(date +%Y%m%d-%H%M%S)

# Cross-platform stat for mtime in epoch seconds.
file_mtime() {
  local f="$1" v
  v="$(stat -c %Y "$f" 2>/dev/null)" || v=""
  [ -z "$v" ] && v="$(stat -f %m "$f" 2>/dev/null)" || true
  [[ "$v" =~ ^[0-9]+$ ]] || v=0
  printf '%s' "$v"
}

LAST_ROLLING_MTIME=0
[ -f "$ROLLING_FILE" ] && LAST_ROLLING_MTIME=$(file_mtime "$ROLLING_FILE")
ROLLING_AGE=$((NOW - LAST_ROLLING_MTIME))

WRITE_FULL=0
case "$EVENT" in
  precompact|sessionend) WRITE_FULL=1 ;;
  stop)
    LAST_FULL_MTIME=0
    [ -f "$LAST_FULL_MARKER" ] && LAST_FULL_MTIME=$(cat "$LAST_FULL_MARKER" 2>/dev/null || echo 0)
    FULL_AGE=$((NOW - LAST_FULL_MTIME))
    [ "$FULL_AGE" -gt 1800 ] && WRITE_FULL=1
    ;;
esac

# Throttle rolling writes on Stop to >= 60s gaps unless writing full.
if [ "$EVENT" = "stop" ] && [ "$ROLLING_AGE" -lt 60 ] && [ "$WRITE_FULL" = "0" ]; then
  exit 0
fi

HEAD="$(git -C "$PROJECT_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
STATUS="$(git -C "$PROJECT_ROOT" status --short 2>/dev/null | head -30)"
LAST_COMMIT="$(git -C "$PROJECT_ROOT" log --oneline -1 2>/dev/null || echo none)"
AHEAD_BEHIND="$(git -C "$PROJECT_ROOT" rev-list --left-right --count "origin/${BRANCH}...HEAD" 2>/dev/null | awk '{printf "behind %s, ahead %s", $1, $2}' || echo '(no remote)')"

# Use python3 for JSON-safe string encoding
STATUS_JSON="$(printf '%s' "${STATUS:-(clean)}" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')"

CONTENT=$(cat <<EOF
{
  "branch": "$BRANCH",
  "head": "$HEAD",
  "event": "$EVENT",
  "timestamp": "$TS_ISO",
  "last_commit": "$LAST_COMMIT",
  "remote": "$AHEAD_BEHIND",
  "status": $STATUS_JSON
}
EOF
)

echo "$CONTENT" > "$ROLLING_FILE"

if [ "$WRITE_FULL" = "1" ]; then
  FULL_FILE="$CHECKPOINT_DIR/${TS_FILE}-auto-${EVENT}.json"
  echo "$CONTENT" > "$FULL_FILE"
  echo "$NOW" > "$LAST_FULL_MARKER"
fi

# Suppress hook output — silent success.
exit 0
