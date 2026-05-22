#!/usr/bin/env bash
# install.sh — global installer for claude-lanes CLIs.
# Symlinks bin/lane, bin/board, bin/dispatch, bin/deferred into a directory on PATH.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${LANES_BIN_DIR:-$HOME/.local/bin}"
BINS=(lane board dispatch deferred)

usage() {
  cat <<EOF
Usage: $0 [--prefix DIR] [--force] [--uninstall]

Symlinks claude-lanes CLIs into a directory on PATH.

Options:
  --prefix DIR    target dir (default: \$LANES_BIN_DIR or ~/.local/bin)
  --force         overwrite existing symlinks/files at target
  --uninstall     remove symlinks instead of creating them
  -h, --help      this help

Environment:
  LANES_BIN_DIR   default prefix if --prefix not given
EOF
}

force=0
uninstall=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix) PREFIX="$2"; shift 2 ;;
    --force) force=1; shift ;;
    --uninstall) uninstall=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown arg: $1" >&2; usage >&2; exit 64 ;;
  esac
done

# Dep checks
need_dep() {
  command -v "$1" >/dev/null 2>&1 || { echo "missing dep: $1 ($2)" >&2; exit 1; }
}
need_dep git "install git >= 2.30"
need_dep jq  "install jq (brew install jq | apt install jq)"
need_dep yq  "install yq v4 from mikefarah/yq (brew install yq | https://github.com/mikefarah/yq/releases)"

# Bash version >= 4
if (( BASH_VERSINFO[0] < 4 )); then
  echo "claude-lanes requires bash >= 4.0 (you have ${BASH_VERSION})." >&2
  echo "On macOS: brew install bash, then add /opt/homebrew/bin/bash (or /usr/local/bin/bash) to /etc/shells and use it." >&2
  exit 1
fi

# yq must be v4 (mikefarah) — kislyuk/yq writes JSON in a different shape
if ! yq --version 2>&1 | grep -q 'mikefarah'; then
  echo "yq must be v4 (mikefarah/yq). Detected: $(yq --version 2>&1)" >&2
  echo "Install: https://github.com/mikefarah/yq/releases" >&2
  exit 1
fi

mkdir -p "$PREFIX"

if (( uninstall )); then
  for b in "${BINS[@]}"; do
    target="$PREFIX/$b"
    if [[ -L "$target" ]]; then
      rm "$target"
      echo "removed $target"
    fi
  done
  exit 0
fi

for b in "${BINS[@]}"; do
  src="$REPO_ROOT/bin/$b"
  target="$PREFIX/$b"
  if [[ ! -x "$src" ]]; then
    echo "missing or non-exec: $src" >&2; exit 1
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    if (( force )); then
      rm -f "$target"
    else
      echo "exists: $target (use --force to overwrite)" >&2; exit 1
    fi
  fi
  ln -s "$src" "$target"
  echo "linked $target -> $src"
done

# PATH advisory
case ":$PATH:" in
  *":$PREFIX:"*) ;;
  *) echo; echo "WARNING: $PREFIX is not in your PATH." >&2
     echo "Add to your shell rc: export PATH=\"$PREFIX:\$PATH\"" >&2 ;;
esac

echo
echo "claude-lanes installed. Try: lane --help"
