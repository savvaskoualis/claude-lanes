#!/usr/bin/env bats
load helpers

setup() { setup_scratch; }
teardown() { teardown_scratch; }

@test "config_load reads valid config and exports CONFIG_* vars" {
  write_minimal_config
  source "$LANES_ROOT/lib/config.sh"
  config_load
  [ "$CONFIG_PROJECT" = "test-proj" ]
  [ "$CONFIG_MAIN_BRANCH" = "main" ]
  [ "$CONFIG_PLANS_DIR" = "docs/plans" ]
}

@test "config_load fails with helpful error when .lanes/config.yaml missing" {
  source "$LANES_ROOT/lib/config.sh"
  run config_load
  [ "$status" -ne 0 ]
  [[ "$output" == *"/lanes-init"* ]]
}

@test "config_render_worktree expands {project} and {slug}" {
  write_minimal_config
  source "$LANES_ROOT/lib/config.sh"
  config_load
  result="$(config_render_worktree my-slug)"
  [ "$result" = "test-proj.my-slug" ]
}
