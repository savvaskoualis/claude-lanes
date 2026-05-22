# claude-lanes

> Lane-based parallel-plan workflow + standardised Claude Code setup, packaged as one plugin.

`claude-lanes` lets you run multiple implementation plans in parallel without them stepping on each other's working trees, branches, or files. Each plan lives in its own git worktree on its own branch, declares the file globs it owns (`locks:`), and shows up on a cross-lane dashboard (`board`). It also bundles the Claude Code setup — session hooks, skill-routing scaffold, plugin enablement — that the workflow expects.

## 60-second install

```bash
git clone https://github.com/savvaskoualis/claude-lanes.git ~/projects/claude-lanes
~/projects/claude-lanes/install.sh           # symlinks bin/ into ~/.local/bin/
cd <your-project>
# enable plugin in .claude/settings.json (or let /lanes-init do it):
claude
> /lanes-init
```

Full install: [docs/install.md](docs/install.md). Adoption from existing workflows: [docs/adopt.md](docs/adopt.md).

## Why lanes?

Git worktrees alone don't tell you what's in flight, where the conflicts are, or whether two plans are about to touch the same code. claude-lanes adds:

- **Plan frontmatter as the source of truth** (slug, lane, branch, status, locks, started).
- **`lane new`** that refuses dirty trees, duplicate branches, lock overlaps.
- **`board`** dashboard showing every active+paused plan with dirty / ahead-behind / last-commit / overlap state.
- **Session hooks** that restore per-worktree checkpoints and surface the board on session start.
- **CLAUDE.md skill-routing scaffold** so the assistant picks one canonical skill per job.

## Concepts

See [docs/concepts.md](docs/concepts.md) for lane / lock / worktree / status / board / dispatch / deferred / hooks / skillOverrides definitions.

## CLIs (after install)

| CLI | Purpose |
|-----|---------|
| `lane <new\|switch\|status\|sync\|pause\|resume\|land\|locks\|gc\|doctor>` | Worktree lifecycle |
| `board [--terse]` | Cross-lane dashboard |
| `dispatch [--yes] <task-file>` | Parallel subagent fan-out (⚠ costs money — dry-run default) |
| `deferred <new\|index>` | Engineering deferred ledger |

## Slash commands (inside Claude)

- `/lanes-init` — bootstrap a project (one-time)
- `/lanes-update` — re-sync template blocks after plugin upgrade
- `/lanes-capture` — surface project-local additions as upstream PR candidates
- `/lane-*`, `/board`, `/dispatch`, `/deferred` — thin wrappers for the CLIs

## Privacy

No telemetry. All state local. See [docs/privacy.md](docs/privacy.md).

## License

MIT. See [LICENSE](LICENSE).
