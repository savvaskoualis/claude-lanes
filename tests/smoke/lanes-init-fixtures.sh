#!/usr/bin/env bash
# Smoke test: copy each example/ fixture to a scratch git repo, simulate
# /lanes-init's *file* operations (settings merge + CLAUDE.md block append +
# scaffold dirs), assert resulting structure. Does not invoke Claude.

set -euo pipefail
cd "$(dirname "$0")/../.."
REPO_ROOT="$(pwd)"

for ex in "$REPO_ROOT"/examples/*/; do
  ex_name=$(basename "$ex")
  echo "=== smoke: $ex_name ==="
  scratch="$(mktemp -d "${TMPDIR:-/tmp}/lanes-smoke-$ex_name.XXXXXX")"
  cp -R "${ex%/}/." "$scratch/"
  cd "$scratch"
  git init -q -b main
  git config user.email "smoke@example.com"
  git config user.name "Smoke"
  # Substitute project_path in config to actual scratch dir
  yq -i ".project_path = \"$scratch\"" .lanes/config.yaml
  git add -A
  git commit -q -m "fixture import"

  # Simulate /lanes-init file ops (CLAUDE.md + settings.json + scaffold)
  mkdir -p .claude
  cp "$REPO_ROOT/templates/settings.json.fragment.json" .claude/settings.json
  {
    echo "# $(basename "$scratch")"
    echo
    cat "$REPO_ROOT/templates/CLAUDE.md.routing-block.md"
    echo
    cat "$REPO_ROOT/templates/CLAUDE.md.stack-autoload-block.md"
  } > CLAUDE.md
  mkdir -p docs/superpowers/{plans,specs} docs/decisions docs/deferred
  cp "$REPO_ROOT/templates/USAGE-LANES.md" docs/USAGE-LANES.md
  cp "$REPO_ROOT/templates/decisions-README.md" docs/decisions/README.md

  # Assertions
  test -f .lanes/config.yaml          || { echo "FAIL: config missing" >&2; exit 1; }
  test -f .claude/settings.json       || { echo "FAIL: settings missing" >&2; exit 1; }
  test -f CLAUDE.md                   || { echo "FAIL: CLAUDE.md missing" >&2; exit 1; }
  grep -q 'claude-lanes:routing:start' CLAUDE.md || { echo "FAIL: routing block missing" >&2; exit 1; }
  grep -q 'SessionStart' .claude/settings.json   || { echo "FAIL: hooks missing" >&2; exit 1; }

  # bin/lane should run with this config (use lane --help as no-op smoke)
  PATH="$REPO_ROOT/bin:$PATH" lane --help >/dev/null || { echo "FAIL: lane --help crashed" >&2; exit 1; }

  cd "$REPO_ROOT"
  rm -rf "$scratch"
  echo "OK: $ex_name"
done
echo
echo "all smokes passed"
