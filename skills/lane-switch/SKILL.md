---
name: lane-switch
description: Use when the user wants to switch to a different plan's worktree. Wraps `lane switch [slug]` — prints `cd <worktree> && claude` for the chosen plan. Refuses on invalid slug or no active plans. Does not change directory itself; Claude Code is per-cwd, so the user must open a new terminal.
---

# /lane-switch

Switch into another plan's worktree.

## When to use

User says any of: "switch to plan <slug>", "jump to <slug>", "go to <slug> worktree", "I want to work on <slug> now", or invokes `/lane-switch` directly.

## How

Invoke via Bash:

```bash
lane switch [slug]
```

- If `<slug>` is omitted on a TTY, a numbered picker is presented over active plans.
- Non-TTY: slug is required; refuses otherwise.

If the user didn't provide a slug, ask which active plan they want to switch to (run `lane status` first to list options).

## What it produces

- Prints the `cd <worktree> && claude` line the user must paste in a new terminal.
- Does NOT change directory in the current session.

## Refusal modes

- Slug not found among active plans → list active plans, ask user to pick.
- No active plans → nothing to switch to; suggest `/lane-new`.
- Non-TTY with no slug → requires explicit slug argument.

## Related

- The user must open a new terminal and paste the printed `cd … && claude` line.
- The SessionStart hook in the target worktree auto-restores its checkpoint.
- `/lane-status` shows all active plans to help the user decide.
- `/lane-resume <slug>` to re-activate a paused plan before switching.
