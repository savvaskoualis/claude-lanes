# Concepts

## Lane

A **lane** is the named scope of a plan (e.g. `backend/auth`, `web/checkout`, `infra`). It bounds what files the plan may touch. The project's lane whitelist (`.lanes/config.yaml` → `lanes:`) constrains valid lane names. When `lanes:` is empty, any lane name is accepted — useful for greenfield projects before you've settled on a topology. When populated, `lane new` refuses names outside the list.

## Lock

A **lock** is a path glob a plan declares it owns (`locks:` in the plan's frontmatter). Two plans overlap if any tracked file matches both their globs. `lane new` and `lane locks` detect overlap and refuse / warn. Locks are advisory when `lock_enforcement: warn` is set, hard-blocking when `lock_enforcement: strict`. The lock checker resolves globs at check-time against `git ls-files`, so new files are automatically covered once committed.

## Worktree

Each plan gets its own git worktree (sibling directory of project root, naming controlled by `worktree_naming` in config). Each worktree is an independent Claude Code session — switching plans means a fresh `cd` + `claude` in a new terminal. Worktrees share the object store, so history is consistent, but HEAD, index, and working tree are entirely separate. `lane land` removes the worktree after merging.

## Status

Plan frontmatter `status:` ∈ `{active, paused, landed}`. Verbs:
- `lane pause <slug>` → `active → paused`
- `lane resume <slug>` → `paused → active`
- `lane land <slug>` → runs land_check, ff-merges to main, removes worktree, sets `landed`.

`board` shows active and paused plans; landed plans are considered done and excluded from the live view (they remain in `plans_dir` as an audit trail).

## Board

`board` is the cross-lane dashboard — table of all active and paused plans, their branches, dirty/ahead-behind state, last commit, and lock conflicts. Running `board` gives you the full picture across every parallel workstream at a glance. The session-start hook injects `board --terse` into context so Claude always knows what else is in flight without you having to narrate it.

## Dispatch

`dispatch` fans a task out across active lanes by spawning `claude` subprocesses. Each lane gets the same prompt prefixed with its plan context. ⚠ Costs money — each subprocess consumes tokens. Default dry-run mode prints what would run; requires `--yes` to actually execute. Parallelism is capped (default 3) and each spawn has a per-turn budget. Use for genuinely parallel tasks like "add telemetry to all services" or "bump this dep everywhere".

## Deferred

`deferred` is the engineering ledger of items we deliberately did not do in the current commit. One file per entry in `docs/deferred/`, regenerated index in `docs/deferred.md`. Separate from strategic backlogs (`TODOS.md`-style) — different scope, different cadence. Deferred items are decisions, not tasks: they record *why* something was skipped, not just *that* it was skipped, so future engineers (or future Claude sessions) can decide whether the reasoning still holds.

## Hooks

Claude Code session hooks shipped by the plugin:
- **SessionStart** → restore checkpoint, run lane-doctor, inject board summary
- **Stop / PreCompact / SessionEnd** → autosave checkpoint

Each hook script reads project root from `$CLAUDE_PROJECT_DIR` and bails silently if no `.lanes/config.yaml` is present — so the hooks are safe to install globally; they're no-ops outside claude-lanes projects.

## skillOverrides

Claude Code allows disabling specific built-in skills per project (`skillOverrides`). The plugin ships an **empty** default — opinions about which skills to disable belong to the consuming project. `templates/settings.json.fragment.json` provides the mechanism; `/lanes-init` invites the user to populate it.

(Reasoning: prescribing tool preferences upstream creates surprise. The plugin wires the slot; you fill it.)
