---
name: lane-land
description: Use when the user wants to land a completed plan to main. Wraps `lane land [slug]` — runs the configured land_check command, rebases onto main, fast-forward merges to main, removes the worktree, deletes the branch. Refuses on dirty tree or rebase conflict. Requires explicit confirmation before merging.
---

# /lane-land

Land a completed plan to main (rebase + ff-merge + cleanup).

## When to use

User says any of: "land <slug>", "merge <slug> to main", "ship <slug>", "finish <slug>", "complete <slug>", or invokes `/lane-land` directly.

## How

Invoke via Bash:

```bash
lane land [slug]
```

- If `<slug>` is omitted on a TTY, a numbered picker is presented over active plans, showing ahead/behind + dirty counts, then prompts y/N confirm.
- Non-TTY: slug is required.

If the user didn't specify a slug, ask which active plan to land. Remind the user to run the verification gate (`superpowers:verification-before-completion`) before landing.

## What it produces

In order:
1. Flips plan frontmatter `status: landed` and commits that change on the plan branch.
2. `git fetch origin --quiet`.
3. `git rebase main` inside the worktree — aborts on conflict.
4. Fast-forwards local `main` via `git fetch . plan/<slug>:main`.
5. `git worktree remove`.
6. `git branch -d`.
7. Runs `land_check_command` from `.lanes/config.yaml` if set (exit non-zero aborts land).
8. Prints `OK <slug> landed on main`.

**Pushing to `origin/main` is NOT automated.** Push separately when ready.

## Refusal modes

- Dirty working tree → commit or stash first.
- Rebase conflict → prints conflicting files + resolve/abort commands; retry after resolution.
- `land_check_command` exits non-zero → land aborted; fix the check, retry.
- User answers N at confirm prompt → aborted, no changes made.

## Related

- Run `superpowers:verification-before-completion` before landing.
- `/lane-sync <slug>` first if the plan is behind main (land will rebase internally, but conflicts are easier to resolve manually).
- `/lane-gc` to prune already-landed worktree records if land was done outside this tool.
- After landing: push to origin/main, then run `/lane-gc` to confirm cleanup.
