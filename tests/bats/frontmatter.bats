#!/usr/bin/env bats
load helpers

setup() { setup_scratch; }
teardown() { teardown_scratch; }

@test "frontmatter_read extracts a top-level scalar" {
  cat >plan.md <<'EOF'
---
slug: foo-bar
lane: backend
status: active
locks: []
---

# Plan
body
EOF
  source "$LANES_ROOT/lib/frontmatter.sh"
  [ "$(frontmatter_read plan.md slug)" = "foo-bar" ]
  [ "$(frontmatter_read plan.md status)" = "active" ]
}

@test "frontmatter_write replaces existing scalar in place" {
  cat >plan.md <<'EOF'
---
slug: foo
status: active
---
body
EOF
  source "$LANES_ROOT/lib/frontmatter.sh"
  frontmatter_write plan.md status landed
  [ "$(frontmatter_read plan.md status)" = "landed" ]
}

@test "frontmatter_locks returns array of locks" {
  cat >plan.md <<'EOF'
---
slug: foo
locks:
  - "src/foo/**"
  - "tests/foo/**"
---
EOF
  source "$LANES_ROOT/lib/frontmatter.sh"
  mapfile -t got < <(frontmatter_locks plan.md) 2>/dev/null || { got=(); while IFS= read -r line; do got+=("$line"); done < <(frontmatter_locks plan.md); }
  [ "${#got[@]}" -eq 2 ]
  [ "${got[0]}" = "src/foo/**" ]
  [ "${got[1]}" = "tests/foo/**" ]
}

@test "frontmatter_read returns empty string for missing key" {
  cat >plan.md <<'EOF'
---
slug: foo
---
EOF
  source "$LANES_ROOT/lib/frontmatter.sh"
  got="$(frontmatter_read plan.md nonexistent)"
  [ -z "$got" ]
}
