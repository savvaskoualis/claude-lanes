---
description: Bootstrap claude-lanes into the current project. Interactive wizard — writes .lanes/config.yaml, merges .claude/settings.json hooks + plugin enable, appends marker-bounded blocks to CLAUDE.md, scaffolds docs/{plans,specs,decisions,deferred} dirs, drops USAGE-LANES.md and starter ADR. Idempotent (refuses on collisions without --force-merge).
---

# /lanes-init

You are bootstrapping the **claude-lanes** plugin into the current project. Run these steps in order. Refuse early on each safety check.

## Step 1 — preflight

1. Verify cwd is a git repo: `git rev-parse --show-toplevel`. If not, refuse: ask user to `git init` first.
2. Verify `lane` CLI is on PATH: `which lane`. If not, refuse: instruct user to run `~/projects/claude-lanes/install.sh` (or wherever they cloned the plugin).
3. Verify `$CLAUDE_PLUGIN_ROOT` is set (Claude Code env). If not, claude-lanes plugin is not enabled — instruct user to enable it.
4. If `.lanes/config.yaml` already exists: refuse unless user explicitly confirmed re-init.

## Step 2 — collect config via AskUserQuestion

Ask the user (one at a time):

- **Main branch?** Options: `main`, `master`, `trunk`, other. Default: detect via `git symbolic-ref refs/remotes/origin/HEAD` or fall back to `main`.
- **Worktree naming convention?** Default `{project}.{slug}`. Alternatives: `{slug}-worktree`, `wt/{slug}`. The default produces sibling-directory worktrees, which most flows expect.
- **Lane whitelist?** Free-form list (or empty = anything allowed). Show shiftnow's as example: `design-system, web/*, backend/*, infra, docs/spec, meta`.
- **Land-check command?** Optional shell command run before `lane land`. Examples: `dotnet test --no-build`, `pnpm test`, empty.

Use the values to render `templates/lanes-config.yaml` (substitute `__PROJECT__`, `__PROJECT_PATH__`, `__MAIN_BRANCH__` with the project's basename, absolute toplevel path, and chosen main branch). Write to `<root>/.lanes/config.yaml`.

## Step 3 — merge `.claude/settings.json`

Read `$CLAUDE_PLUGIN_ROOT/templates/settings.json.fragment.json`. If `<root>/.claude/settings.json` exists, deep-merge (preserve project keys; if a key conflicts — same hook event already present — refuse with diff preview and instruct manual reconcile + `--force-merge` flag). If it doesn't exist, write the fragment as the whole file.

Use `jq` for the merge:

```bash
jq -s '.[0] * .[1]' .claude/settings.json "$CLAUDE_PLUGIN_ROOT/templates/settings.json.fragment.json" > .claude/settings.json.new
```

Show diff via `diff -u .claude/settings.json .claude/settings.json.new`. If no conflicts, `mv .claude/settings.json.new .claude/settings.json`.

## Step 4 — append CLAUDE.md marker blocks

If `<root>/CLAUDE.md` does not exist, create it with a single H1 (project name).

Append the two marker-bounded blocks (read from `$CLAUDE_PLUGIN_ROOT/templates/CLAUDE.md.routing-block.md` and `$CLAUDE_PLUGIN_ROOT/templates/CLAUDE.md.stack-autoload-block.md`) to the end of CLAUDE.md. If the markers already exist, refuse — that means a previous init ran; user should `/lanes-update` instead.

## Step 5 — scaffold doc directories

Create empty (`mkdir -p`) if missing:

- `docs/superpowers/plans/`
- `docs/superpowers/specs/`
- `docs/decisions/`
- `docs/deferred/`

Drop into project:

- `docs/USAGE-LANES.md` ← copy `$CLAUDE_PLUGIN_ROOT/templates/USAGE-LANES.md`
- `docs/decisions/README.md` ← copy `$CLAUDE_PLUGIN_ROOT/templates/decisions-README.md`
- `docs/decisions/0001-parallel-plan-workflow.md` ← copy `$CLAUDE_PLUGIN_ROOT/templates/adr-template.md`, substitute `__NUMBER__=0001`, `__TITLE__=Parallel-plan workflow via claude-lanes`, `__DATE__=$(date +%F)`. Pre-fill Context/Decision/Consequences from a short prose template (see below).

ADR 0001 Context/Decision/Consequences pre-fill (apply via Edit after copy):

```
## Context

We need a way to run multiple plans in parallel without them stepping on each other's working trees, branches, or files. Single-checkout flows force serialisation and lose context every switch.

## Decision

Adopt the claude-lanes plugin: one git worktree per plan, frontmatter-declared lock globs to detect overlap, a CLI dashboard (`lane`, `board`), and session hooks for per-worktree checkpoint restore.

## Consequences

- One sibling directory per active plan.
- Plans declare `locks:` in frontmatter; `lane new` refuses overlapping lanes.
- Lane CLI provides the lifecycle verbs; the assistant invokes them via `/lane-*` skills.
- Replaces any prior single-checkout / PR-as-state workflow.
```

## Step 6 — update .gitignore

Append (if not already present):

```
.lanes/state/
```

## Step 7 — write summary, suggest commit

Print: "✓ claude-lanes initialised. Files created/modified: [list]. Suggested commit: `git add .lanes/ .claude/settings.json CLAUDE.md docs/ .gitignore && git commit -m 'chore: adopt claude-lanes workflow'`."

Do **not** commit on the user's behalf — let them review the diffs first.
