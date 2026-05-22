---
name: lane-pause
description: Use when the user wants to pause an active plan to hide it from the board without deleting the worktree. Wraps `lane pause [slug]` — flips plan frontmatter status from active to paused. The worktree and branch remain on disk. Run `/lane-resume` to reactivate.
---

# /lane-pause

Pause an active plan (flip status active → paused).

## When to use

User says any of: "pause <slug>", "put <slug> on hold", "hide <slug> from the board", "suspend work on <slug>", or invokes `/lane-pause` directly.

## How

Invoke via Bash:

```bash
lane pause [slug]
```

- If `<slug>` is omitted on a TTY, a numbered picker is presented over active plans.
- Non-TTY: slug is required.

If the user didn't specify a slug, ask which active plan to pause.

## What it produces

- Edits the plan file's frontmatter: `status: active` → `status: paused`.
- Prints `OK <slug> status -> paused`.
- Notes that the edit is uncommitted in the worktree; user should commit when ready.
- The worktree and branch remain on disk untouched.
- `lane status` will hide this plan from the default view.

## Refusal modes

- Slug not found among active plans → list active plans.
- Plan already paused → no-op or inform user.

## Related

- `/lane-resume <slug>` to flip back to active.
- `/lane-switch <slug>` after resuming to re-enter the worktree.
- `/lane-doctor` warns on plans paused > 14 days.
- `/lane-gc` does NOT touch paused plans — only `status: landed` worktrees.
