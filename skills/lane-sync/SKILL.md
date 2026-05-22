---
name: lane-sync
description: Use when the user wants to rebase a plan branch onto main after other plans have landed. Wraps `lane sync [slug]` — fetches origin and rebases the plan's worktree onto main. Refuses on dirty working tree. Prints conflicting files on rebase failure and gives the resolve/abort commands.
---

# /lane-sync

Rebase a plan branch onto the latest main.

## When to use

User says any of: "sync <slug> with main", "rebase <slug> onto main", "bring <slug> up to date", "another plan landed, update mine", or invokes `/lane-sync` directly.

## How

Invoke via Bash:

```bash
lane sync [slug]
```

- If `<slug>` is omitted on a TTY, a numbered picker is presented over active plans.
- Non-TTY: slug is required.

If the user didn't specify a slug, ask which plan to sync.

## What it produces

- Runs `git fetch origin` then `git rebase main` inside the target worktree.
- On success: prints `OK <slug> rebased; now N ahead / 0 behind main`.
- On conflict: lists files needing resolution, with `rebase --continue` and `rebase --abort` commands.

## Refusal modes

- Dirty working tree → commit or stash changes first; lane sync refuses to run on a dirty tree.
- Slug not found among active plans → list active plans.

## Related

- Run after another plan lands (the landed plan is now on main; yours is behind).
- A conflict in a file your plan's `locks:` doesn't claim = lock violation by whoever landed. After resolving, file a deferred item.
- `/lane-doctor` reports behind-main counts; >5 commits behind triggers a WARN.
- `/lane-land` requires sync (it runs rebase internally) before fast-forward.
