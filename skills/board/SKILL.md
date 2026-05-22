---
name: board
description: Use when the user wants the cross-lane dashboard showing all active (and optionally paused) plans. Wraps `board [--terse]` — alias for `lane status`. Use --terse for one-line-per-plan output suitable for hook context or quick orientation. Read-only.
---

# /board

Cross-lane dashboard — alias for `lane status`.

## When to use

User says any of: "show the board", "board", "what's on the board?", "show all plans", "quick board", or invokes `/board` directly. Also used in hook context (board-summary.sh) with `--terse`.

## How

Invoke via Bash:

```bash
board [--terse]
```

- Default: full table with SLUG, LANE, BRANCH, DIRTY, ↑/↓ main, LAST.
- `--terse`: one line per plan (slug + status + dirty + ahead/behind). Used by the board-summary SessionStart hook.

## What it produces

Full mode: table of active plans with columns SLUG, LANE, BRANCH, DIRTY, ↑/↓ main, LAST commit.

Terse mode: compact one-liner per plan, suitable for injection into session context.

No active plans: prints `(no active plans)`.

## Refusal modes

- No refusal modes. Read-only, always safe to run.

## Related

- Equivalent to `/lane-status` — use whichever feels natural.
- The SessionStart hook `board-summary.sh` calls `board --terse` to inject context.
- `/lane-new` to spawn a new plan after reviewing the board.
- `/lane-locks` to check for overlaps before spawning.
