---
name: lane-new
description: Use when the user wants to spawn a new plan + worktree. Wraps `lane new <lane> <slug>` — creates git worktree, scaffolds plan file with frontmatter, prints next-step `cd ... && claude` hint. Refuses on dirty tree, invalid slug, lane not in whitelist, or branch collision.
---

# /lane-new

Spawn a new plan worktree.

## When to use

User says any of: "start a new plan", "spawn a lane", "new worktree", "begin work on <slug>", or invokes `/lane-new` directly.

## How

Invoke via Bash:

```bash
lane new <lane> <slug>
```

- `<lane>` must be in the project's whitelist (`.lanes/config.yaml` → `lanes:`). If empty whitelist, any name allowed.
- `<slug>` must match `[a-z0-9-]+`.

If the user didn't provide both, ask for the missing one before calling. Lane whitelist is in `.lanes/config.yaml` — read it to suggest options.

## What it produces

- New worktree at `<dirname of project_path>/<worktree_naming rendered>` (e.g. `myproject.<slug>`).
- New branch `plan/<slug>` off `main_branch`.
- Plan file at `<plans_dir>/<YYYY-MM-DD>-<slug>.md` with frontmatter (status: active, empty locks).
- Prints `cd <worktree> && claude` next-step.

## Refusal modes

- Dirty working tree → commit/stash first.
- Branch `plan/<slug>` already exists → use `/lane-resume <slug>` or pick a new slug.
- Lane not in whitelist → edit `.lanes/config.yaml` or pick from listed options.
- Slug invalid → must match `[a-z0-9-]+`.

## Related

- After `/lane-new`: the user must `cd <worktree>` and start a new Claude session there. Plans live per-worktree.
- Pair with `superpowers:writing-plans` to fill the new plan body.
- `/lane-status` (or `board`) shows the running picture.
