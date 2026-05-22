#!/usr/bin/env bats
load helpers

setup() {
  setup_scratch
  write_minimal_config
  yq -i '.lanes = ["backend/*", "infra"]' .lanes/config.yaml
  git add -A; git commit -q -m "setup"
}
teardown() {
  # Best-effort cleanup of any sibling worktree this test may have created.
  parent="$(dirname "$SCRATCH")"
  rm -rf "$parent/test-proj.my-slug" 2>/dev/null || true
  cd "$SCRATCH" 2>/dev/null && git worktree prune 2>/dev/null || true
  teardown_scratch
}

@test "lane new creates worktree + plan with valid frontmatter" {
  run "$LANES_ROOT/bin/lane" new backend/foo my-slug
  [ "$status" -eq 0 ]
  [[ "$output" == *"lane created"* ]]
  parent="$(dirname "$SCRATCH")"
  [ -d "$parent/test-proj.my-slug" ]
  plan_file=$(ls docs/plans/*-my-slug.md)
  source "$LANES_ROOT/lib/frontmatter.sh"
  [ "$(frontmatter_read "$plan_file" slug)" = "my-slug" ]
  [ "$(frontmatter_read "$plan_file" status)" = "active" ]
}

@test "lane new refuses invalid slug" {
  run "$LANES_ROOT/bin/lane" new backend/foo BAD_SLUG
  [ "$status" -ne 0 ]
  [[ "$output" == *"slug must match"* ]]
}

@test "lane new refuses lane not in whitelist" {
  run "$LANES_ROOT/bin/lane" new web/foo my-slug
  [ "$status" -ne 0 ]
  [[ "$output" == *"not in whitelist"* ]]
}

@test "lane new refuses dirty tree" {
  echo dirty > dirty.txt
  run "$LANES_ROOT/bin/lane" new infra my-slug
  [ "$status" -ne 0 ]
  [[ "$output" == *"dirty"* ]]
}
