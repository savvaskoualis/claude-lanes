#!/usr/bin/env bats
load helpers

setup() {
  setup_scratch
  write_minimal_config
  mkdir -p "$LANES_ROOT/templates"
  if [[ ! -f "$LANES_ROOT/templates/deferred-entry.md" ]]; then
    cat >"$LANES_ROOT/templates/deferred-entry.md" <<'EOF'
# __TITLE__

**Id:** __ID__
**Date:** __DATE__
**Status:** open

## Why deferred

## What we'd do

EOF
  fi
}
teardown() { teardown_scratch; }

@test "deferred new creates entry from template with id/title/date substituted" {
  run "$LANES_ROOT/bin/deferred" new my-id "My title"
  [ "$status" -eq 0 ]
  [ -f "docs/deferred/my-id.md" ]
  grep -q "^# My title$" docs/deferred/my-id.md
  grep -q "Id:.*my-id" docs/deferred/my-id.md
}

@test "deferred index rebuilds deferred.md from entries" {
  "$LANES_ROOT/bin/deferred" new a "First"
  "$LANES_ROOT/bin/deferred" new b "Second"
  run "$LANES_ROOT/bin/deferred" index
  [ "$status" -eq 0 ]
  [ -f "docs/deferred.md" ]
  grep -q "First" docs/deferred.md
  grep -q "Second" docs/deferred.md
}
