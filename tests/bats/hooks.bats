#!/usr/bin/env bats
load helpers

setup() {
  setup_scratch
  write_minimal_config
  mkdir -p docs/plans
  cat >docs/plans/2026-05-22-foo.md <<EOF
---
slug: foo
lane: backend
branch: plan/foo
worktree: /tmp/x
status: active
locks: []
---
EOF
  export CLAUDE_PROJECT_DIR="$SCRATCH"
}
teardown() { teardown_scratch; }

@test "board-summary.sh emits something when active plans exist" {
  run "$LANES_ROOT/hooks/board-summary.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"foo"* ]]
}

@test "session-restore.sh exits 0 silently when no checkpoint exists" {
  run "$LANES_ROOT/hooks/session-restore.sh"
  [ "$status" -eq 0 ]
}

@test "all hooks exit 0 silently when project has no .lanes/config.yaml" {
  rm .lanes/config.yaml
  for h in autosave-checkpoint.sh session-restore.sh board-summary.sh lane-doctor.sh; do
    run "$LANES_ROOT/hooks/$h"
    [ "$status" -eq 0 ]
  done
}
