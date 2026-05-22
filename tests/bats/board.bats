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
started: 2026-05-22
locks: []
---
EOF
  cat >docs/plans/2026-05-22-bar.md <<EOF
---
slug: bar
lane: infra
branch: plan/bar
worktree: /tmp/y
status: paused
started: 2026-05-21
locks: []
---
EOF
  git add -A; git commit -q -m "plans"
}
teardown() { teardown_scratch; }

@test "board lists both active and paused plans" {
  run "$LANES_ROOT/bin/board"
  [ "$status" -eq 0 ]
  [[ "$output" == *"foo"* ]]
  [[ "$output" == *"bar"* ]]
}

@test "board --terse prints one line per active plan, excludes paused" {
  run "$LANES_ROOT/bin/board" --terse
  [ "$status" -eq 0 ]
  [[ "$output" == *"foo"* ]]
  [[ "$output" != *"bar"* ]]
}
