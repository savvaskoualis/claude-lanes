---
name: lane-gc
description: Use when the user wants to prune landed worktrees and clean up orphan plan branches. Wraps `lane gc` — removes worktrees whose plan frontmatter shows status landed, deletes their branches, and flags plan/* branches with no worktree. Idempotent; never touches active or paused plans.
---

# /lane-gc

Prune landed worktrees and flag orphan plan branches.

## When to use

User says any of: "garbage collect lanes", "prune landed worktrees", "lane gc", "clean up old plans", "gc", or invokes `/lane-gc` directly. Run periodically after multiple plans land.

## How

Invoke via Bash:

```bash
lane gc
```

## What it produces

For each worktree with `status: landed` in plan frontmatter:
- Runs `git worktree remove`.
- Deletes the `plan/<slug>` branch.
- Prints `-> prune landed worktree <path>...`.

For each `plan/*` branch that has no corresponding worktree (orphan):
- Prints a warning flagging the orphan; does NOT delete automatically.

Final summary: `OK gc: pruned N, flagged M`.

## Refusal modes

- Active plans: never touched.
- Paused plans: never touched.
- Canonical worktree: never touched.
- Orphan branches: flagged but NOT deleted (manual review required).

## Related

- Run after `/lane-land` to confirm cleanup of the landed worktree.
- `/lane-status` before gc to confirm which plans are active vs landed.
- `/lane-doctor` also flags `status: landed` worktrees that gc hasn't pruned yet.
- To delete an orphan branch manually: `git branch -d plan/<slug>` (confirm it's truly abandoned first).
