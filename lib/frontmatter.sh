# lib/frontmatter.sh — read/write YAML frontmatter on markdown files.
# Frontmatter block is delimited by --- on its own line at the top of file.

# Extract YAML block from a markdown file to stdout.
_frontmatter_extract() {
  local file="$1"
  awk '
    BEGIN { in_fm=0; emitted=0 }
    /^---[[:space:]]*$/ {
      if (!emitted) { in_fm = !in_fm; if (!in_fm) { emitted=1; exit }; next }
    }
    in_fm { print }
  ' "$file"
}

# Read a top-level scalar. Args: <file> <key>
frontmatter_read() {
  local file="$1" key="$2"
  _frontmatter_extract "$file" | yq -r ".$key // \"\""
}

# Read locks array. Args: <file>
frontmatter_locks() {
  local file="$1"
  _frontmatter_extract "$file" | yq -r '.locks[]?'
}

# Write/replace a top-level scalar. Args: <file> <key> <value>
# Preserves body verbatim. Idempotent.
frontmatter_write() {
  local file="$1" key="$2" value="$3"
  local fm body
  fm="$(_frontmatter_extract "$file")"
  body="$(awk '
    BEGIN { in_fm=0; past=0 }
    /^---[[:space:]]*$/ {
      if (!past) { in_fm = !in_fm; if (!in_fm) past=1; next }
    }
    past && !in_fm { print }
  ' "$file")"
  local new_fm
  new_fm="$(echo "$fm" | yq ".$key = \"$value\"")"
  {
    echo "---"
    echo "$new_fm"
    echo "---"
    echo "$body"
  } > "$file.tmp"
  mv "$file.tmp" "$file"
}
