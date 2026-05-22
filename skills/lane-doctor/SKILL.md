---
name: lane-doctor
description: Use when the user wants to audit the current parallel-development state for issues. Wraps `lane doctor` — checks canonical branch cleanliness, per-plan dirty and behind-main counts, lock overlaps, stale paused plans, orphan branches, and unlanded worktrees. Read-only; the SessionStart hook runs this automatically on each session open.
---

# /lane-doctor

Audit current worktree and parallel-plan health.

## When to use

User says any of: "run lane doctor", "check lane health", "audit parallel state", "what's wrong with my lanes?", "doctor", or invokes `/lane-doctor` directly. Also invoked automatically by the SessionStart hook — if WARN/ERR lines appear at session open, they came from this.

## How

Invoke via Bash:

```bash
lane doctor
```

For quiet mode (hook context — only emits if issues found):

```bash
lane doctor --quiet
```

## What it produces

Checks performed:
- Canonical clone: is it on `main_branch`? Any uncommitted files?
- Per active plan: dirty file count + commits behind main (>5 warns).
- Lock overlaps across active plans.
- Paused plans aged > 14 days (warns).
- Orphan `plan/*` branches with no worktree.
- `status: landed` worktrees that `lane gc` hasn't removed yet.

Output format:
```
OK <check description>
WARN <slug>: 8 commits behind main — run: lane sync <slug>
ERR <slug>: worktree missing on disk
```

`--quiet` suppresses OK lines; only WARN/ERR are printed.

## Refusal modes

- No refusal modes. Read-only; never modifies state. Safe to run any time, including in parallel.

## Related

- The SessionStart hook runs `lane doctor --quiet` automatically — fix WARN/ERR before coding.
- `/lane-sync <slug>` to resolve behind-main warnings.
- `/lane-gc` to resolve landed-but-not-pruned warnings.
- `/lane-resume` + `/lane-land` to resolve stale paused-plan warnings.
