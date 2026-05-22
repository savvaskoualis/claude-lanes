---
name: lane-resume
description: Use when the user wants to reactivate a paused plan and bring it back to the active board. Wraps `lane resume [slug]` — flips plan frontmatter status from paused to active. Picker shows only paused plans. Pair with `/lane-switch` to re-enter the worktree.
---

# /lane-resume

Resume a paused plan (flip status paused → active).

## When to use

User says any of: "resume <slug>", "reactivate <slug>", "bring <slug> back", "unpause <slug>", "continue work on <slug>", or invokes `/lane-resume` directly.

## How

Invoke via Bash:

```bash
lane resume [slug]
```

- If `<slug>` is omitted on a TTY, a numbered picker is presented over **paused** plans.
- Non-TTY: slug is required.

If the user didn't specify a slug, ask which paused plan to resume. Run `lane status --all` (or read plan files) to list paused options if needed.

## What it produces

- Edits the plan file's frontmatter: `status: paused` → `status: active`.
- Prints `OK <slug> status -> active`.
- The plan reappears in `lane status` output.

## Refusal modes

- Slug not found among paused plans → list paused plans.
- Plan is already active → no-op or inform user.

## Related

- `/lane-switch <slug>` after resuming to open a Claude session in the worktree.
- `/lane-sync <slug>` after resuming to catch up with main if behind.
- `/lane-pause <slug>` is the inverse operation.
- `/lane-doctor` warns on plans paused > 14 days — resume or land them.
