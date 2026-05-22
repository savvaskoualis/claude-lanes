# Adopting claude-lanes

This guide covers migrating to claude-lanes from three common starting points. In all cases, install the plugin first: see [install.md](install.md).

---

## Starting point 1: No workflow (greenfield)

You have a project but no parallel-plan workflow in place. This is the easiest case.

1. Open a Claude Code session in your project root.
2. Run `/lanes-init`.
3. Answer the prompts (project name, main branch, lane whitelist).
4. The wizard creates `.lanes/config.yaml`, adds hook entries to `.claude/settings.json`, appends the routing block and stack-autoload block to `CLAUDE.md`, and scaffolds `docs/plans/`, `docs/specs/`, `docs/decisions/`, `docs/deferred/`.
5. Commit the generated files: `git add .lanes .claude CLAUDE.md docs && git commit -m "chore: add claude-lanes"`
6. Start a plan: `/lane-new backend auth-refactor`

That's it. No state to migrate.

---

## Starting point 2: PR-centric workflow (`/claim` + `/handoff` style)

You already have a workflow built around draft PRs as plan state, a `queue.md` file, and skills like `/claim`, `/handoff`, and `/resume`. Adopting claude-lanes means replacing that per-project state with the plugin's structure.

### Step-by-step

**1. Run `/lanes-init`** to scaffold the plugin structure. When the wizard asks about `plans_dir`, point it at wherever your existing plan files live (e.g. `docs/superpowers/plans`).

**2. Disable the old skills.** In `.claude/settings.json`, add the old skill names to `skillOverrides` → `off`:

```json
"skillOverrides": {
  "off": ["claim", "handoff", "resume"]
}
```

You can also remove or archive the old skill files if they live in the project. The routing block added by `/lanes-init` takes precedence for lane-related requests.

**3. Archive `queue.md`.** Move it to `docs/archive/queue-<date>.md` so it's preserved but not in the active path. Create a brief `docs/plans/README.md` noting the migration date.

**4. Convert open WIP entries.** For each open WIP PR or queue entry:

   a. Create a plan file: `/lane-new <lane> <slug>` — or write the plan file manually if you'd rather not create a worktree yet.

   b. Fill frontmatter (`status: paused` if you're not actively working it, `status: active` if you are).

   c. Copy the relevant context from the old PR body into the plan file's `## Context` section.

   d. If the work is already on a branch, add `branch: <name>` to the plan frontmatter. `lane switch` will use it.

   e. Close (but don't delete) the draft PR with a comment: "Migrated to claude-lanes plan `<slug>`."

**5. Handle the `queue.md` "Next" section.** Items not yet started become plan files with `status: paused`. Add them with `/lane-new <lane> <slug>` and then `lane pause <slug>`.

**6. Verify.** Run `lane status` — you should see all migrated plans in the board. Run `lane doctor` to catch any frontmatter issues.

**7. Commit.** Stage the new plan files, the updated `.claude/settings.json`, and the archived queue: `git add . && git commit -m "chore: migrate to claude-lanes"`

### What to keep from the old workflow

- ADR files in `docs/decisions/` — claude-lanes uses the same convention.
- Spec documents — move them into `specs_dir` (default `docs/specs/`).
- Deferred items — convert to `deferred new <slug> "<why>"` entries.

---

## Starting point 3: Single-checkout serial work

You work on one thing at a time, committing to a feature branch and switching manually. No parallel state exists.

Adopting parallel lanes is the entire benefit here — you gain the ability to switch context cleanly without stashing or committing half-baked work.

1. Run `/lanes-init` to scaffold the config and hooks.
2. Convert your current in-progress branch into a plan: create a plan file pointing at that branch (`branch: <your-current-branch>`), set `status: active`.
3. When you want to start a second workstream, `/lane-new` creates a fresh worktree rather than interrupting what you're doing.
4. `board` shows both in parallel; `lane switch` prints the `cd` command to hop between them.

No queue to archive, no PRs to convert. The migration is just running the wizard and creating one plan file for your in-progress work.
