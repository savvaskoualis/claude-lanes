# Hook Reference

claude-lanes ships four hook scripts under `hooks/`. All hooks bail silently (exit 0) when no `.lanes/config.yaml` is found in `$CLAUDE_PROJECT_DIR` — they are safe to install globally and become no-ops outside claude-lanes projects.

---

## `autosave-checkpoint.sh`

**Event:** `Stop`, `PreCompact`, `SessionEnd`

**Purpose:** Persists the current session's work context as a rolling JSON checkpoint so the next session can restore it without narrating what happened.

**Reads:**
- `$CLAUDE_PROJECT_DIR/.lanes/config.yaml` — presence check only
- `git -C $PROJECT_ROOT rev-parse --abbrev-ref HEAD` — current branch name

**Writes:**
- `$PROJECT_ROOT/.lanes/state/checkpoints/<branch-safe>-rolling.json` — rolling snapshot updated on every fire
- `$PROJECT_ROOT/.lanes/state/checkpoints/<branch-safe>-full-<timestamp>.json` — full snapshot written periodically (once per ~30 min of active work, tracked via `.last-auto-full` marker)

**Invocation:** Receives `$1` ∈ `{stop, precompact, sessionend}` from the hook event. Behavior is identical across events — the argument is stored in the checkpoint for diagnostics only.

**Failure mode:** Missing config → exits 0 silently. Git errors (detached HEAD, outside repo) → branch defaults to `unknown`; checkpoint still written. The hook is registered as `async: true` for `Stop` so it does not block the Claude process from terminating.

---

## `session-restore.sh`

**Event:** `SessionStart`

**Purpose:** Reads the most recent rolling checkpoint for the current branch and injects it into the Claude context so the model resumes with awareness of prior session state.

**Reads:**
- `$CLAUDE_PROJECT_DIR/.lanes/config.yaml` — presence check
- `$PROJECT_ROOT/.lanes/state/checkpoints/<branch-safe>-rolling.json` — checkpoint written by `autosave-checkpoint.sh`

**Writes:** Nothing — read-only hook. Emits a `hookSpecificOutput.additionalContext` JSON payload to stdout for Claude Code to inject.

**Failure mode:** Missing config → exits 0 silently. No checkpoint file → exits 0 silently (first session on a branch, normal). Malformed JSON in checkpoint → Python prints a warning to stderr, hook still exits 0 so session starts cleanly.

---

## `board-summary.sh`

**Event:** `SessionStart`

**Purpose:** Injects a terse cross-lane status table into the session context so Claude knows what other workstreams are in flight without the user narrating it.

**Reads:**
- `$CLAUDE_PROJECT_DIR/.lanes/config.yaml` — presence check
- Invokes `$PLUGIN_ROOT/bin/board --terse` to build the table from plan frontmatter

**Writes:** Nothing — emits a `hookSpecificOutput.additionalContext` JSON payload to stdout for Claude Code to inject. The context block is labeled `### Board — active lane summary at session start` with `slug | branch | ↑↓main | dirty | last-commit` columns.

**Failure mode:** Missing config → exits 0 silently. `bin/board` not executable → exits 0 silently. `board --terse` returns empty (no active plans) → exits 0 silently, injecting no context.

---

## `lane-doctor.sh`

**Event:** `SessionStart`

**Purpose:** Runs `lane doctor --quiet` and, if warnings or errors are present, surfaces them as an injected context block so the user sees lane health issues at the top of the session rather than stumbling on them mid-work.

**Reads:**
- `$CLAUDE_PROJECT_DIR/.lanes/config.yaml` — presence check
- Invokes `$PLUGIN_ROOT/bin/lane doctor --quiet`; doctor internally reads config, plan files, worktree state, and lock overlaps

**Writes:** Nothing — emits a `hookSpecificOutput.additionalContext` JSON payload when `WARN` or `ERR` lines are present. Silent (exits 0 without output) when doctor reports all-OK.

**Failure mode:** Missing config → exits 0 silently. `bin/lane` not executable → exits 0 silently. Doctor errors that would crash the hook are caught by `|| true` so the session always starts.
