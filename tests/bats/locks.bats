#!/usr/bin/env bats
load helpers

setup() {
  setup_scratch
  mkdir -p src/{foo,bar,shared} tests/{foo,bar}
  touch src/foo/a.cs src/bar/b.cs src/shared/c.cs tests/foo/a_test.cs
  git add -A
  git commit -q -m "files"
}
teardown() { teardown_scratch; }

@test "locks_overlap returns 0 (overlap) when globs share a tracked file" {
  source "$LANES_ROOT/lib/locks.sh"
  run locks_overlap "src/foo/**" "src/foo/*.cs"
  [ "$status" -eq 0 ]
}

@test "locks_overlap returns 1 (no overlap) when globs are disjoint" {
  source "$LANES_ROOT/lib/locks.sh"
  run locks_overlap "src/foo/**" "src/bar/**"
  [ "$status" -eq 1 ]
}

@test "locks_overlap detects overlap through shared dir" {
  source "$LANES_ROOT/lib/locks.sh"
  run locks_overlap "src/shared/**" "src/**/c.cs"
  [ "$status" -eq 0 ]
}

@test "locks_files_matching expands a glob to tracked files" {
  source "$LANES_ROOT/lib/locks.sh"
  got_count=0
  while IFS= read -r line; do got_count=$((got_count+1)); last="$line"; done < <(locks_files_matching "src/foo/**")
  [ "$got_count" -eq 1 ]
  [ "$last" = "src/foo/a.cs" ]
}
