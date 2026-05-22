# lib/config.sh — load and query .lanes/config.yaml.
# Sourced, not executed.

CONFIG_LOADED=0

config_load() {
  local root
  if [[ -n "${LANES_PROJECT_ROOT:-}" ]]; then
    root="$LANES_PROJECT_ROOT"
  else
    root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
      echo "claude-lanes: not in a git repo (and LANES_PROJECT_ROOT not set)" >&2
      return 1
    }
  fi

  local cfg="$root/.lanes/config.yaml"
  if [[ ! -f "$cfg" ]]; then
    echo "claude-lanes: no .lanes/config.yaml at $root. Run /lanes-init first." >&2
    return 1
  fi

  # All CONFIG_* vars are intentionally exported for callers that source this file.
  # shellcheck disable=SC2034
  CONFIG_ROOT="$root"
  # shellcheck disable=SC2034
  CONFIG_PROJECT="$(yq -r '.project // ""' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_PROJECT_PATH="$(yq -r '.project_path // ""' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_MAIN_BRANCH="$(yq -r '.main_branch // "main"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_WORKTREE_NAMING="$(yq -r '.worktree_naming // "{project}.{slug}"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_PLANS_DIR="$(yq -r '.plans_dir // "docs/plans"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_SPECS_DIR="$(yq -r '.specs_dir // "docs/specs"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_DECISIONS_DIR="$(yq -r '.decisions_dir // "docs/decisions"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_DEFERRED_DIR="$(yq -r '.deferred_dir // "docs/deferred"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_PLAN_FILENAME_PATTERN="$(yq -r '.plan_filename_pattern // "{date}-{slug}.md"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_ADR_FILENAME_PATTERN="$(yq -r '.adr_filename_pattern // "{number}-{slug}.md"' "$cfg")"
  # shellcheck disable=SC2034
  CONFIG_LAND_CHECK_COMMAND="$(yq -r '.land_check_command // ""' "$cfg")"

  # Lane whitelist (array). Empty array = no whitelist (anything allowed).
  # Use process substitution + read loop for bash 3 compatibility (no mapfile).
  CONFIG_LANES=()
  while IFS= read -r line; do
    [[ -n "$line" ]] && CONFIG_LANES+=("$line")
  done < <(yq -r '.lanes[]?' "$cfg")

  # shellcheck disable=SC2034
  CONFIG_LOADED=1
}

# Render worktree name from CONFIG_WORKTREE_NAMING. Args: <slug>
config_render_worktree() {
  local slug="$1"
  local out="$CONFIG_WORKTREE_NAMING"
  out="${out//\{project\}/$CONFIG_PROJECT}"
  out="${out//\{slug\}/$slug}"
  echo "$out"
}

# Render plan filename. Args: <date YYYY-MM-DD> <slug>
config_render_plan_filename() {
  local date="$1" slug="$2"
  local out="$CONFIG_PLAN_FILENAME_PATTERN"
  out="${out//\{date\}/$date}"
  out="${out//\{slug\}/$slug}"
  echo "$out"
}

# Worktree absolute path = sibling of project_path. Args: <slug>
config_worktree_abspath() {
  local slug="$1"
  local parent
  parent="$(dirname "$CONFIG_PROJECT_PATH")"
  echo "$parent/$(config_render_worktree "$slug")"
}

# Validate lane against whitelist. Empty whitelist = always pass.
# Whitelist entries support trailing /* glob (e.g. backend/*).
config_lane_allowed() {
  local lane="$1"
  if (( ${#CONFIG_LANES[@]} == 0 )); then return 0; fi
  local entry
  for entry in "${CONFIG_LANES[@]}"; do
    if [[ "$entry" == "$lane" ]]; then return 0; fi
    # glob support: backend/* matches backend/shifts
    if [[ "$entry" == *"/*" ]]; then
      local prefix="${entry%/*}"
      if [[ "$lane" == "$prefix"/* ]]; then return 0; fi
    fi
  done
  return 1
}
