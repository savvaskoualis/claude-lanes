#!/usr/bin/env bats
load helpers

setup() { setup_scratch; echo content > file.txt; git add file.txt; git commit -q -m "f"; }
teardown() { teardown_scratch; }

@test "git_dirty returns 1 on clean tree" {
  source "$LANES_ROOT/lib/git.sh"
  run git_dirty
  [ "$status" -eq 1 ]
}

@test "git_dirty returns 0 when tree is dirty" {
  echo modified > file.txt
  source "$LANES_ROOT/lib/git.sh"
  run git_dirty
  [ "$status" -eq 0 ]
}

@test "git_branch_exists detects existing branch" {
  git branch other
  source "$LANES_ROOT/lib/git.sh"
  run git_branch_exists other
  [ "$status" -eq 0 ]
  run git_branch_exists missing
  [ "$status" -eq 1 ]
}

@test "git_ahead_behind returns counts vs ref" {
  git branch feat
  git checkout -q feat
  echo more > file.txt; git commit -q -am "f2"
  source "$LANES_ROOT/lib/git.sh"
  read -r ahead behind < <(git_ahead_behind main)
  [ "$ahead" = "1" ]
  [ "$behind" = "0" ]
}
