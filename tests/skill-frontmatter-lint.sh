#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
for s in skills/*/SKILL.md; do
  # Extract the YAML frontmatter block (between the two --- markers)
  fm="$(sed -n '/^---$/,/^---$/p' "$s" | sed '1d;$d')"
  # Use grep to extract values (descriptions may contain : which breaks yq)
  name="$(printf '%s\n' "$fm" | grep '^name:' | sed 's/^name:[[:space:]]*//')"
  desc="$(printf '%s\n' "$fm" | grep '^description:' | sed 's/^description:[[:space:]]*//')"
  if [[ -z "$name" ]]; then echo "MISSING name: $s" >&2; fail=1; fi
  if [[ -z "$desc" || ${#desc} -lt 40 ]]; then echo "WEAK description (<40 chars): $s" >&2; fail=1; fi
done
[[ $fail -eq 0 ]] && echo "skill frontmatter: clean"
exit $fail
