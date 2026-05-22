# Config Reference

`.lanes/config.yaml` adapts the claude-lanes plugin to any project shape. Every key below is documented with type, default, and an example. The file lives at the repo root of each consuming project (not inside the plugin itself).

## `project`

**Type:** string. **Default:** none (required).

The display name for the project. Used in `worktree_naming`, in `board` output, and in plan-file headers. Keep it short and slug-friendly — it is embedded in directory names if `worktree_naming` references `{project}`.

Example:
```yaml
project: my-app
```

## `project_path`

**Type:** absolute path string. **Default:** none (required).

Absolute path to the project's working tree (the canonical clone, not a worktree). Worktrees land as siblings of this directory. Hooks and scripts resolve relative paths against this value. Must not contain a trailing slash.

Example:
```yaml
project_path: /Users/alice/code/my-app
```

## `main_branch`

**Type:** string. **Default:** `main`.

The integration branch that `lane land` merges into. Must exist. If your project uses `master` or a release branch as its trunk, override here. `lane land` performs a fast-forward merge from the plan's branch onto this branch; it refuses if the merge is not fast-forwardable.

Example:
```yaml
main_branch: master
```

## `worktree_naming`

**Type:** string (template). **Default:** `"{project}.{slug}"`.

Template for the worktree directory name. Supports `{project}` and `{slug}` placeholders. The worktree is created as a sibling of `project_path`. For example, if `project_path` is `/Users/alice/code/my-app` and `worktree_naming` is `"{project}.{slug}"`, a plan named `api-auth` in project `my-app` creates `/Users/alice/code/my-app.api-auth`.

Example:
```yaml
worktree_naming: "{project}.{slug}"
```

## `plans_dir`

**Type:** relative path string. **Default:** `docs/superpowers/plans`.

Directory (relative to project root) where plan `.md` files are stored. `lane new` creates new plan files here. `board` reads plan frontmatter from here. The directory is created on first use if it does not exist.

Example:
```yaml
plans_dir: docs/plans
```

## `specs_dir`

**Type:** relative path string. **Default:** `docs/superpowers/specs`.

Directory for spec documents — pre-plan research or requirements docs. Not used by CLI commands directly, but surfaced in `board` output and referenced in plan frontmatter conventions. `/lane-new` prompts for a linked spec from this directory.

Example:
```yaml
specs_dir: docs/specs
```

## `decisions_dir`

**Type:** relative path string. **Default:** `docs/decisions`.

Directory for Architecture Decision Records (ADRs). `lane land` can optionally prompt for an ADR when landing a plan that changed significant architecture. The `adr_filename_pattern` key controls naming inside this directory.

Example:
```yaml
decisions_dir: docs/decisions
```

## `deferred_dir`

**Type:** relative path string. **Default:** `docs/deferred`.

Directory where deferred-item files are stored (one `.md` per item). The `deferred` CLI regenerates `docs/deferred.md` as an index over files in this directory. Keep this close to your plans directory so the full context of "what we decided not to do" is co-located with the plans that made those decisions.

Example:
```yaml
deferred_dir: docs/deferred
```

## `plan_filename_pattern`

**Type:** string (template). **Default:** `"{date}-{slug}.md"`.

Template for plan file names. Supports `{date}` (YYYY-MM-DD), `{slug}`, and `{lane}` placeholders. The resulting file is created under `plans_dir`. Choose a pattern that sorts chronologically and is unique — the default `{date}-{slug}.md` satisfies both.

Example:
```yaml
plan_filename_pattern: "{date}-{slug}.md"
```

## `adr_filename_pattern`

**Type:** string (template). **Default:** `"{number}-{slug}.md"`.

Template for ADR file names. Supports `{number}` (zero-padded 3-digit sequence, auto-incremented from existing files) and `{slug}`. ADRs are stored in `decisions_dir`. The zero-padded number ensures alphabetical order equals creation order.

Example:
```yaml
adr_filename_pattern: "{number}-{slug}.md"
```

## `lanes`

**Type:** list of strings. **Default:** `[]` (empty — all lane names accepted).

Whitelist of valid lane names for this project. When non-empty, `lane new` refuses any lane not in this list, preventing typos and enforcing your team's topology. A sensible set for a monorepo might be `[backend, frontend, infra, data, docs]`. Leave empty during early project exploration.

Example:
```yaml
lanes:
  - backend
  - frontend
  - infra
```

## `land_check_command`

**Type:** string (shell command). **Default:** `""` (no check).

Shell command run by `lane land` before merging. If the command exits non-zero, the land is aborted. Use this for your CI equivalent — e.g. `make test`, `dotnet test`, or `pnpm test --run`. An empty string skips the check entirely. The command runs in the worktree directory.

Example:
```yaml
land_check_command: "make test"
```

## `skill_overrides_extra`

**Type:** object with `off` and `on` lists. **Default:** `{ off: [], on: [] }`.

Project-specific skill toggles applied on top of the plugin's own `skillOverrides`. Skills listed under `off` are disabled; skills listed under `on` are enabled. This is the consuming project's way to tune Claude's skill routing without modifying plugin files directly. `/lanes-init` leaves this empty and invites you to fill it.

Example:
```yaml
skill_overrides_extra:
  off:
    - some-built-in-skill
  on: []
```

## `claude_lanes_version`

**Type:** string (semver). **Default:** none (written by `/lanes-init`).

Records which version of claude-lanes was used to initialize this project. `/lanes-update` reads this to detect drift between the project's config and the installed plugin. Not enforced at runtime — informational only, but used by `lane doctor` to warn when the plugin has been upgraded and templates may be stale.

Example:
```yaml
claude_lanes_version: 0.1.0
```
