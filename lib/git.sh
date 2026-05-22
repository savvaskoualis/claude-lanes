# lib/git.sh — git helpers used by bin/lane and bin/board.

git_dirty() {
  [[ -n "$(git status --porcelain 2>/dev/null)" ]]
}

git_branch_exists() {
  local b="$1"
  git show-ref --verify --quiet "refs/heads/$b"
}

# Output "<ahead> <behind>" vs given ref. Args: <ref>
git_ahead_behind() {
  local ref="$1"
  git rev-list --left-right --count "HEAD...$ref" 2>/dev/null | awk '{print $1, $2}'
}

git_current_branch() {
  git rev-parse --abbrev-ref HEAD 2>/dev/null
}

git_last_commit_short() {
  git log -1 --format='%h %s' 2>/dev/null
}

# List all worktrees with branch. Output: "<path><TAB><branch>" per line.
git_worktrees() {
  git worktree list --porcelain | awk '
    /^worktree / { wt=$2 }
    /^branch refs\/heads\// { sub("^branch refs/heads/", "", $0); print wt "\t" $0 }
  '
}
