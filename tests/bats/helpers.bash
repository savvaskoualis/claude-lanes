# Common setup for bats tests against claude-lanes lib/ and bin/.
LANES_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"

# Make scratch project dir per test, clean up after.
setup_scratch() {
  SCRATCH="$(mktemp -d "${TMPDIR:-/tmp}/lanes-test.XXXXXX")"
  cd "$SCRATCH"
  git init -q -b main
  git config user.email "test@example.com"
  git config user.name "Test"
  git commit -q --allow-empty -m "root"
}

teardown_scratch() {
  cd /
  rm -rf "$SCRATCH"
}

# Write a minimal valid .lanes/config.yaml in the scratch dir.
write_minimal_config() {
  mkdir -p .lanes
  cat >.lanes/config.yaml <<EOF
project: test-proj
project_path: $SCRATCH
main_branch: main
worktree_naming: "{project}.{slug}"
plans_dir: docs/plans
specs_dir: docs/specs
decisions_dir: docs/decisions
deferred_dir: docs/deferred
plan_filename_pattern: "{date}-{slug}.md"
adr_filename_pattern: "{number}-{slug}.md"
lanes: []
land_check_command: ""
skill_overrides_extra:
  off: []
  on: []
EOF
}
