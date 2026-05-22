# Skill Reference

Alphabetical index of every skill shipped by claude-lanes. Each skill is a `SKILL.md` file under `skills/<name>/`. Invoke via the Claude Code Skill tool or by typing the skill name with a `/` prefix.

| Skill | Purpose | CLI verb |
|-------|---------|----------|
| `board` | Cross-lane dashboard — table of all active (and optionally paused) plans with branch, dirty/ahead-behind, last commit. `--terse` for one-line output. Read-only. | `board [--terse]` |
| `deferred` | Manage the engineering deferred-items ledger. Create per-entry markdown files and regenerate the index. Safe for parallel use (each entry is a separate file). | `deferred new` / `deferred index` |
| `dispatch` | Fan a task out across active lanes by spawning `claude` subprocesses. Dry-run by default; requires `--yes`. Caps parallelism and per-spawn turn budget. Costs money. | `dispatch` |
| `lane-doctor` | Audit parallel-development state: canonical branch cleanliness, dirty worktrees, behind-main counts, lock overlaps, stale paused plans, orphan branches. Read-only. | `lane doctor` |
| `lane-gc` | Prune landed worktrees and orphan branches. Removes worktrees whose plan is `status: landed`, deletes branches, flags orphans. Idempotent; never touches active/paused plans. | `lane gc` |
| `lane-land` | Land a completed plan to main. Runs `land_check_command`, rebases onto main, fast-forward merges, removes worktree and branch. Refuses on dirty tree or conflict. Requires confirmation. | `lane land [slug]` |
| `lane-locks` | Check for file-lock overlaps between active plans. Reads `locks:` from all active plan frontmatter and prints any overlapping glob entries. Read-only. | `lane locks` |
| `lane-new` | Spawn a new plan and git worktree. Scaffolds plan file with frontmatter, prints `cd … && claude` hint. Refuses on dirty tree, invalid lane, slug collision, or branch collision. | `lane new <lane> <slug>` |
| `lane-pause` | Pause an active plan without deleting the worktree. Flips frontmatter `status: active → paused`. Worktree and branch remain on disk. | `lane pause [slug]` |
| `lane-resume` | Reactivate a paused plan. Flips frontmatter `status: paused → active`. Picker shows only paused plans. | `lane resume [slug]` |
| `lane-status` | Dashboard of active and paused plans. Alias for `board`. Prints slug, lane, branch, dirty count, ahead/behind main, and last commit per plan. | `lane status` |
| `lane-switch` | Switch to a different plan's worktree. Prints `cd <worktree> && claude` for the chosen plan. Does not change directory — the user opens a new terminal. | `lane switch [slug]` |
| `lane-sync` | Rebase a plan branch onto main after other plans have landed. Fetches origin, rebases worktree onto main. Refuses on dirty tree; prints conflict instructions on failure. | `lane sync [slug]` |

## Plugin commands (not skills)

The following are Claude Code **commands** (markdown files under `commands/`) rather than skills — they are invoked as `/lanes-*` but are not routed through the Skill tool:

| Command | Purpose |
|---------|---------|
| `/lanes-init` | Bootstrap wizard — adds hooks, templates, and `.lanes/config.yaml` to a project. |
| `/lanes-update` | Re-sync template blocks (routing block, stack-autoload block, settings fragment) with diff preview. |
| `/lanes-capture` | Surface project-local additions as upstream PR candidates. |
