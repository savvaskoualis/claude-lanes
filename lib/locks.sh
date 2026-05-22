# lib/locks.sh — lock-glob overlap detection via git-tracked-file intersection.

# List tracked files matching a glob. Args: <glob>
# Uses git ls-files with pathspec magic :(glob) for **-aware matching.
locks_files_matching() {
  local glob="$1"
  git ls-files -- ":(glob)$glob" 2>/dev/null || true
}

# Return 0 if two globs share any tracked file, 1 otherwise.
# Args: <glob_a> <glob_b>
locks_overlap() {
  local a="$1" b="$2"
  local files_a files_b
  files_a="$(locks_files_matching "$a" | sort -u)"
  files_b="$(locks_files_matching "$b" | sort -u)"
  if [[ -z "$files_a" || -z "$files_b" ]]; then return 1; fi
  # comm -12 needs sorted input
  if [[ -n "$(comm -12 <(echo "$files_a") <(echo "$files_b"))" ]]; then
    return 0
  fi
  return 1
}

# Given a plans dir and a set of candidate locks, return conflicting (plan_file, conflicting_glob) pairs.
# Args: <plans_dir> <candidate_lock_1> [candidate_lock_2 ...]
# Output (stdout): tab-separated "plan_file<TAB>existing_glob<TAB>candidate_glob" per conflict.
locks_find_conflicts() {
  local plans_dir="$1"; shift
  local candidates=("$@")
  local plan_file existing_glob cand
  for plan_file in "$plans_dir"/*.md; do
    [[ -f "$plan_file" ]] || continue
    local status
    status="$(frontmatter_read "$plan_file" status)"
    [[ "$status" == "active" ]] || continue
    while IFS= read -r existing_glob; do
      [[ -n "$existing_glob" ]] || continue
      for cand in "${candidates[@]}"; do
        if locks_overlap "$existing_glob" "$cand"; then
          printf '%s\t%s\t%s\n' "$plan_file" "$existing_glob" "$cand"
        fi
      done
    done < <(frontmatter_locks "$plan_file")
  done
}
