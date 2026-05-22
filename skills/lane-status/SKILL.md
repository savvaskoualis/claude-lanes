---
name: lane-status
description: Use when the user wants to see the dashboard of active and paused plans across all lanes. Wraps `lane status` (alias: `board`) — prints a table of slugs, lanes, branches, dirty counts, ahead/behind main, and last commit. Run this at the start of every session to orient.
---

# /lane-status

Display the cross-lane dashboard of active plans.

## When to use

User says any of: "show me the board", "what plans are active?", "lane status", "what's running?", "orient me", "what's in flight?", or invokes `/lane-status` directly. Also run this automatically at session start before any planning or execution.

## How

Invoke via Bash:

```bash
lane status
```

Or equivalently:

```bash
board
```

## What it produces

A table with columns:
- `SLUG` — the plan identifier
- `LANE` — the lane category
- `BRANCH` — the git branch (`plan/<slug>`)
- `DIRTY` — count of uncommitted changes in the worktree
- `↑/↓ main` — commits ahead / behind main
- `LAST` — short SHA + last commit message

Paused plans are hidden by default. No active plans → prints `(no active plans)`.

## Refusal modes

- No refusal modes. Read-only, always safe to run.

## Related

- Run at session start before spawning new plans (check for collisions).
- `/lane-new` to spawn a new plan after reviewing the board.
- `/lane-locks` to check for file-level lock overlaps between active plans.
- `board --terse` for one-line-per-plan output (useful in hook context).
