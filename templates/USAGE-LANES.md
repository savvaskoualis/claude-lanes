# Using the lane workflow — teach-me walkthrough

This is the **operator manual** for working two or more plans in parallel using `lane` and the `lane-*` slash skills. It explains WHEN and HOW to use lanes.

If you remember nothing else:

> One **lane** per plan. One **worktree** per plan. `lane status` is the dashboard. `lane new` to start. `lane switch` to jump. **Claude Code is per-cwd — switching means a new terminal.**

---

## 0. Mental model in 60 seconds

```
<worktree_parent>/
├── project/                    ← canonical clone, branch = main
├── project.landing-page/       ← worktree, branch = plan/landing-page
├── project.api-refactor/       ← worktree, branch = plan/api-refactor
└── project.deploy-pipeline/    ← worktree, branch = plan/deploy-pipeline
```

Each worktree is a normal directory you can `cd` into. Run a separate `claude` session per worktree. Each session has its own checkpoint, its own dirty state, its own context. They don't see each other.

Plans declare themselves via YAML front-matter in `docs/superpowers/plans/<date>-<slug>.md`. `lane status` reads those files and shows the live picture.

---

## 1. Quick reference (copy this once you've read the walkthrough)

| Want to… | Command |
|----------|---------|
| See what's running | `lane status` |
| Start a new plan | `lane new` (wizard) or `lane new <lane> <slug>` |
| Switch into another plan | `lane switch` (picker) or `lane switch <slug>` |
| Sync / pause / resume / land | `lane <verb>` (picker) or `lane <verb> <slug>` |
| In Claude session | `/lane-status`, `/lane-new`, `/lane-switch`, … |
| Help | `lane help` |

Every verb that takes a slug accepts it interactively when omitted on a TTY:
- `lane new` → wizard (lane menu → slug prompt with kebab-case validation)
- `lane switch / sync / pause / land` → numbered picker over **active** plans
- `lane resume` → numbered picker over **paused** plans
- Non-TTY (CI, pipes) → refuses with a helpful error; pass the args.

Slash skills are thin wrappers — they run the same CLI. When alone in a terminal, use `lane` directly. When in a Claude session, use `/lane-*`.

---

## 2. Walkthrough — spinning up a parallel plan from scratch

You're on `main` in `<worktree_parent>/project/`. One slice is shipped. Now you want to start new work without losing the option to come back to polish the prior slice if needed.

### 2a. Check the board first

```bash
$ cd <worktree_parent>/project
$ lane status
SLUG              LANE              BRANCH                 DIRTY  ↑/↓ main  LAST
(no active plans)
```

Clean. Good. Nothing to collide with.

### 2b. Spawn the worktree

```bash
$ lane new backend/api api-refactor
→ creating worktree <worktree_parent>/project.api-refactor on branch plan/api-refactor (off main)…
→ scaffolding plan <worktree_parent>/project.api-refactor/docs/superpowers/plans/2026-05-22-api-refactor.md…

✓ lane created
  slug:     api-refactor
  lane:     backend/api
  branch:   plan/api-refactor
  worktree: <worktree_parent>/project.api-refactor
  plan:     <worktree_parent>/project.api-refactor/docs/superpowers/plans/2026-05-22-api-refactor.md

next: cd <worktree_parent>/project.api-refactor && claude
```

What just happened:
- A new git worktree exists at `<worktree_parent>/project.api-refactor/`. Its working tree is checked out to a fresh `plan/api-refactor` branch based off the current `main`.
- A plan file was scaffolded inside that worktree with the front-matter pre-filled (slug, lane, branch, worktree, started date, empty locks, status: active).
- Nothing changed in `<worktree_parent>/project/`. Your `main` checkout is untouched.

### 2c. Jump into the new session

```bash
$ cd <worktree_parent>/project.api-refactor && claude
```

A new Claude Code session starts. Its `SessionStart` hook auto-restores any prior checkpoint for that worktree (none yet — this is the first time). You now write the plan body the usual way:

> superpowers:writing-plans — fill in goal, file map, steps, locks

The plan file's `locks:` field starts empty. Fill it in before any code is written — list every glob this plan may touch. For example:

```yaml
locks:
  - src/api/**
  - tests/api/**
```

### 2d. While that session runs, you can start another lane

Open a second terminal. Back in canonical:

```bash
$ cd <worktree_parent>/project
$ lane new infra deploy-pipeline
…
next: cd <worktree_parent>/project.deploy-pipeline && claude
```

Two worktrees, two sessions, two independent slices. Each Claude session sees its own cwd, its own checkpoint, its own dirty state.

---

## 3. Switching between active plans

```bash
$ lane status
SLUG              LANE              BRANCH                  DIRTY  ↑/↓ main  LAST
api-refactor      backend/api       plan/api-refactor       2      3/0       a91f2c1 test(api): repository spec
deploy-pipeline   infra             plan/deploy-pipeline    0      1/0       6612a08 chore(infra): caddy role bump
```

You want to jump back to `api-refactor`:

```bash
$ lane switch api-refactor
→ switch to api-refactor

  cd <worktree_parent>/project.api-refactor && claude

(copy the line above; `claude` will auto-restore the worktree's checkpoint)
```

Open a new terminal, paste, hit enter. The SessionStart hook auto-loads the last checkpoint from that worktree. You're picking up where you left off.

**Why doesn't `lane switch` just `cd` for me?** Claude Code is a process per cwd. There is no in-process directory switch. The closest thing is to **start a new Claude session in the target worktree**. tmux / iTerm / Conductor tabs make this near-instant.

---

## 3a. Session start — automatic doctor

Every time you start a Claude Code session in this repo (canonical or any worktree), a SessionStart hook runs `lane doctor --quiet` and injects any WARN/ERR lines into the session as additional context. So Claude sees parallel-development issues before you type your first message.

A clean state stays silent — the hook only emits when there's something to know:

```
### Lane doctor — parallel-development state

WARN landing-page: 8 commits behind main — run: lane sync landing-page
WARN api-refactor: paused 17 days — still relevant?
WARN canonical has 1 uncommitted file(s) on main — commit or stash to keep main clean

doctor: 3 warning(s)
```

Run manually any time: `lane doctor` (full output, including OK lines) or `/lane-doctor` from inside a Claude session.

Checks:
- canonical branch + cleanliness
- per-active-plan: dirty count + behind-main count (>5 warns)
- lock overlaps across active plans
- paused plans aged > 14 days
- orphan `plan/*` branches (no worktree)
- `status: landed` worktrees that `lane gc` hasn't pruned yet

Read-only. Never modifies state. Safe to run any time, including in parallel with everything else.

## 4. Inside the per-plan Claude session

You don't need `lane` from inside a plan's session for routine work. The slash skills are still available:

- `/lane-status` — same board, useful when deciding what to do next
- `/lane-switch <other-slug>` — print the switch line when you want to flip to another plan

Routine work uses the canonical pipeline: TDD → commit → `/review` → `superpowers:requesting-code-review` → commit. All commits land on `plan/<slug>` inside the worktree. Nothing touches `main` until the plan lands.

---

## 5. Syncing a plan with main

When another plan lands, the rest are now behind main. Bring a plan up to date:

```bash
$ lane sync api-refactor
-> fetching origin...
-> rebasing onto main...
OK api-refactor rebased; now 7 ahead / 0 behind main
```

What it does: refuses to run on a dirty worktree, runs `git fetch origin`, then `git rebase main` inside the worktree. On conflict, it prints the unresolved files grouped:

```
lane sync: rebase hit a conflict
files needing resolution:
src/api/routes.ts
resolve, then: git -C <worktree_parent>/project.api-refactor rebase --continue
or abort: git -C <worktree_parent>/project.api-refactor rebase --abort
```

A conflict in a file your lane doesn't own = lock violation by whoever landed. After resolving, file a deferred item to make the lock honest.

## 6. Landing a plan

Verification gate complete? One command:

```bash
$ lane land api-refactor
-> flipping status to landed in plan file...
-> fetching origin...
-> rebasing onto main...
-> fast-forwarding main to plan/api-refactor...
-> removing worktree <worktree_parent>/project.api-refactor...
-> deleting branch plan/api-refactor...
OK api-refactor landed on main
```

The script:

1. Flips the plan's front-matter `status: landed` (and commits that edit on the plan branch so it lands atomically with the rest of the work)
2. `git fetch origin --quiet`
3. `git rebase main` inside the worktree — aborts on conflict; you resolve manually then retry
4. Fast-forwards local `main` via `git fetch . plan/<slug>:main` — does NOT touch whichever branch the canonical checkout has out
5. `git worktree remove`
6. `git branch -d`

**Pushing to `origin/main` is not automated.** Push when you're ready. Run `lane status` to confirm the slug is gone.

## 7. Pause / resume

Switching focus and want a plan to stop cluttering `lane status`?

```bash
$ lane pause api-refactor
OK api-refactor status -> paused
(plan file edit in worktree is uncommitted; commit when ready)
```

`status: active` flips to `status: paused`. The worktree + branch stay on disk; `lane status` hides paused plans. Resume:

```bash
$ lane resume api-refactor
OK api-refactor status -> active
```

Then `/lane-switch api-refactor` to re-enter.

## 8. Lock collision check

Before starting a new plan — or any time you suspect overlap:

```bash
$ lane locks
OK no literal lock overlaps across 3 active plan(s)
(detects exact-string overlaps only; future: glob-match)
```

When a collision exists:

```bash
$ lane locks
overlap src/shared/config.ts
  feature-a  <->  feature-b
2 overlap(s) detected — resolve by splitting the plan, narrowing locks, or merging serially
```

Options:
- **Split** — narrow the locks so the two plans touch different sub-globs
- **Serialise** — add `depends_on: [<other-slug>]` to one plan's front-matter; land the other first
- **Merge** — combine into one plan if they're truly editing the same thing

Phase 1 = literal-string match only. Future phases will glob-match against the actual filesystem.

## 9. Garbage collection

After several lands, `git worktree list` can grow noisy. `lane gc` is idempotent cleanup:

```bash
$ lane gc
-> prune landed worktree <worktree_parent>/project.landing-page...
OK gc: pruned 1, flagged 0
```

What it does:
- Removes any worktree whose plan front-matter shows `status: landed`
- Deletes the matching `plan/<slug>` branch
- Flags `plan/*` branches that have no worktree (orphans — likely abandoned)

Paused and active plans are never touched. The canonical worktree is never touched.

---

## 10. Lane discipline — the part that matters

The mechanism above is just plumbing. The thing that makes parallelism actually work is **honesty about what your plan touches**.

### Pick the right lane

Choose lanes that reflect your project's module structure. Common conventions:

| If you're editing… | Lane example |
|--------------------|------|
| A new feature area | `web/<feature>` or `backend/<module>` |
| Shared UI primitives | `design-system` |
| Infrastructure | `infra` |
| ADRs, specs | `docs/spec` |
| Dev tooling, CLAUDE.md, lane config | `meta` |

Adapt these to your project's actual directory layout. Define your lane whitelist in `.lanes/config.yaml`.

### Fill in `locks:` honestly

Anything your plan will create / modify / delete goes in `locks:` as a glob. Before another plan starts in any lane, you check whether its locks overlap with yours.

Run `lane locks` before starting a new plan to scan for overlaps automatically.

### Shared-surface files

The biggest collision risk is files that many plans want to edit simultaneously. Mitigate by:

- **Per-entry files** — `docs/deferred/<id>.md` (use `deferred new <id> <title>` rather than editing a shared index)
- **Per-namespace files** — i18n, per-module configs, per-topic docs
- **Serialised ownership** — some files (root config, global tokens) must be owned by one lane at a time (`meta` or `design-system` by convention)

---

## 11. Cheat sheet (print this)

```
START      lane new [<lane> <slug>]  wizard (or one-shot) — create worktree
ORIENT     lane status               table of active plans
SWITCH     lane switch [<slug>]      picker — print cd-and-claude line
SYNC       lane sync [<slug>]        picker — fetch + rebase onto main
PAUSE      lane pause [<slug>]       picker — flip status: active -> paused
RESUME     lane resume [<slug>]      picker over paused — flip back to active
LAND       lane land [<slug>]        picker + confirm — rebase + ff-merge + cleanup
LOCKS      lane locks                overlap detector
GC         lane gc                   prune landed + flag orphans
DOCTOR     lane doctor [--quiet]     audit parallel state (runs on SessionStart)
HELP       lane help                 usage

INTERACTIVE  Omit slug on a TTY -> numbered picker. Pipe stdin -> refused.
             `lane new` no-args -> lane menu + kebab-case slug prompt.
             `lane land` shows ahead/behind + dirty counts -> y/N confirm.

CANONICAL CWD  <worktree_parent>/project/         ← run lane commands from here
WORKTREES      <worktree_parent>/project.<slug>/  ← one per plan

CLAUDE     Per cwd. Switch = new terminal in target worktree.
           SessionStart hook auto-restores that worktree's checkpoint.
```

---

## 12. Common mistakes to avoid

| Mistake | Fix |
|---------|-----|
| Running `lane new` from inside a worktree | Always run from the canonical clone. The script will still work but the plan file ends up in the wrong cwd. |
| Forgetting to fill `locks:` | Do it before writing code. Otherwise you don't know if another lane will collide. |
| Using a feature lane to edit shared root files | Route shared-file edits through the owning lane (`meta` or `design-system`). Queue in deferred or serialize. |
| Committing direct to `main` | Don't. Use a worktree even for "small" changes that grow to ≥2 commits. |
| Picking a slug that matches a landed plan | Pick a new one; landed plans keep their slug. |
| Leaving `status: active` on a landed plan | `lane status` will still show it. Flip to `landed` immediately after merge. |

---

## 13. When to NOT use lane

- One-line typo fix → just edit on `main` and commit.
- ADRs / docs-only changes that are ≤1 commit → `main`.
- Hotfix that has to ship now → `main` (or a hotfix branch you ff-merge in minutes).

The lane workflow exists for plans ≥2 commits that benefit from isolation and parallelism. Don't ceremonialise the trivial.

---

## 14. Roadmap

**Phase 1 (shipped):** `new`, `status`, `switch`. Plan template. Three skills. This doc.

**Phase 2 (shipped):** `sync`, `pause`, `resume`, `land`, `locks`, `gc`. Shared-surface guidance.

**Phase 3 (planned):**
- Glob-match `lane locks` against actual filesystem (current = literal string match only)
- `lane status --all` to surface paused plans
- tmux / Conductor session bridges (auto-spawn new claude in target worktree)
- CI gate on lane discipline (lock-overlap pre-commit hook)
- Cross-machine worktree sync
