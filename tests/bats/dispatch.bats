#!/usr/bin/env bats
load helpers

setup() { setup_scratch; write_minimal_config; }
teardown() { teardown_scratch; }

@test "dispatch with no --yes prints dry-run plan, does not spawn" {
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
  echo "do the thing" > task.txt
  run "$LANES_ROOT/bin/dispatch" task.txt
  [ "$status" -eq 0 ]
  [[ "$output" == *"would spawn"* || "$output" == *"dry-run"* ]]
}

@test "dispatch --help shows cost warning" {
  run "$LANES_ROOT/bin/dispatch" --help
  [[ "$output" == *"COSTS MONEY"* ]]
}
