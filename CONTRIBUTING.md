# Contributing

## Dev setup

```bash
git clone https://github.com/savvaskoualis/claude-lanes.git
cd claude-lanes
brew install bash jq yq shellcheck bats-core  # or apt equivalents
make all                                       # run every check
```

## Branch + PR

- Branch from `main`. Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `ci:`, `chore:`, `refactor:`).
- One change per PR. Keep PRs reviewable.
- All tests (bats, shellcheck, skill-frontmatter-lint, smoke, markdownlint, link-check) must pass.
- Add a CHANGELOG entry under `[Unreleased]`.

## Testing

```bash
make test         # bats only
make shellcheck   # shell lint
make lint         # skill frontmatter
make smoke        # /lanes-init smoke
make all          # everything
```

## What we'll merge

- Bug fixes with a failing-then-passing test.
- New CLI verbs that have a tests/bats/ entry.
- Doc improvements.
- New examples/ fixtures (must pass smoke).

## What we won't merge

- Personal / project-specific content (lane names, skill-routing rows for tools the plugin doesn't ship).
- Telemetry, analytics, "phone home" features.
- Breaking config-schema changes without a deprecation window + migration note.
