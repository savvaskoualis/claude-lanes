---
name: dispatch
description: Use when the user wants to fan a task out across multiple active lanes in parallel by spawning claude subprocesses. WARNING: costs money. Default is dry-run; pass --yes to actually fire. Caps parallelism (default 3) and per-spawn turns (default 20).
---

# /dispatch

⚠ COSTS MONEY. Default behaviour is dry-run — prints planned spawns without firing.

Fan a task out across active lanes by spawning parallel `claude` subprocesses.

## When to use

User says any of: "dispatch this task to all lanes", "run this in parallel across plans", "fan out <task-file>", "spawn agents for each lane", or invokes `/dispatch` directly.

Always confirm the user intends to spend money before passing `--yes`. Show the dry-run output first unless the user has already seen it and explicitly said "go ahead".

## How

Invoke via Bash:

```bash
dispatch [--yes] [--max-parallel N] [--max-turns N] <task-file>
```

- Default: **dry-run** — prints the planned spawns with worktree paths and task summary. No `claude` processes are started.
- `--yes`: disables dry-run and fires the spawns. Ask the user to confirm before using this flag.
- `--max-parallel N`: cap concurrent `claude` subprocesses (default 3).
- `--max-turns N`: cap turns per spawned `claude` session (default 20).
- `<task-file>`: path to a file containing the task prompt to pass to each spawned session.

If the user didn't provide `<task-file>`, ask for it before calling.

## What it produces

Dry-run (default):
- Lists each active worktree that will receive a spawn.
- Shows the task summary.
- Prints `[dry-run] N spawns planned — re-run with --yes to execute`.

Live run (`--yes`):
- Spawns up to `--max-parallel` `claude` processes, one per active worktree.
- Each process receives `<task-file>` content as its prompt.
- Prints spawn confirmations and per-worktree exit codes when complete.

## Refusal modes

- No active plans → nothing to dispatch to.
- `<task-file>` not found → error.
- Without `--yes`: always dry-run, never fires real spawns.

## Related

- Review `/lane-status` before dispatching to confirm which worktrees will receive the task.
- `/lane-locks` to verify no overlaps before running cross-lane work.
- Each spawned session is independent; it doesn't see the others' state.
- Use `/lane-land` per plan after dispatch completes to merge results.
