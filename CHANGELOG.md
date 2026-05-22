# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changed

### Fixed

## [0.1.0] - 2026-05-22

### Added
- `bin/lane` — worktree lifecycle CLI (new, switch, status, sync, pause, resume, land, locks, gc, doctor).
- `bin/board` — cross-lane dashboard with `--terse` mode for hook injection.
- `bin/dispatch` — parallel subagent fan-out with dry-run-default cost guardrails.
- `bin/deferred` — engineering deferred-items ledger + index regen.
- 13 Claude Code skills (`/lane-*`, `/board`, `/dispatch`, `/deferred`).
- 4 slash commands (`/lane`, `/board`, `/deferred`, `/dispatch`) + 3 management commands (`/lanes-init`, `/lanes-update`, `/lanes-capture`).
- 4 session hooks (autosave-checkpoint, session-restore, board-summary, lane-doctor) shipped from `$CLAUDE_PLUGIN_ROOT` for central upgrade.
- Templates: lanes-config.yaml, settings.json fragment, CLAUDE.md routing + stack-autoload blocks, plan/ADR/deferred templates, USAGE-LANES.md operator manual.
- 4 example fixtures: single-app, monorepo, dotnet-modular-monolith, web-only.
- Documentation: install, adopt, concepts, config-reference, hook-reference, skill-reference, privacy.
- CI: bats + shellcheck + skill-frontmatter-lint + markdownlint + link-check + smoke (linux + macos).
- MIT license, Contributor Covenant 2.1 reference, security policy, issue + PR templates.

[0.1.0]: https://github.com/savvaskoualis/claude-lanes/releases/tag/v0.1.0
