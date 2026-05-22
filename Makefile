.PHONY: test shellcheck lint smoke all install uninstall release help

help:
	@echo "Targets:"
	@echo "  test       — bats unit tests"
	@echo "  shellcheck — shell lint"
	@echo "  lint       — skill frontmatter lint"
	@echo "  smoke      — /lanes-init smoke against fixtures"
	@echo "  all        — every check"
	@echo "  install    — symlink bins into ~/.local/bin"
	@echo "  uninstall  — remove symlinks"
	@echo "  release VERSION=x.y.z — bump manifest+changelog, tag, push"

test:
	bats tests/bats/

shellcheck:
	./tests/shellcheck.sh

lint:
	./tests/skill-frontmatter-lint.sh

smoke:
	./tests/smoke/lanes-init-fixtures.sh

all: shellcheck lint test smoke
	@echo "all checks passed"

install:
	./install.sh

uninstall:
	./install.sh --uninstall

release:
	@test -n "$(VERSION)" || { echo "Usage: make release VERSION=x.y.z" >&2; exit 64; }
	@echo "Bumping plugin.json to $(VERSION)..."
	jq --arg v "$(VERSION)" '.version = $$v' .claude-plugin/plugin.json > .claude-plugin/plugin.json.tmp
	mv .claude-plugin/plugin.json.tmp .claude-plugin/plugin.json
	@echo "Prepending CHANGELOG entry..."
	@printf '## [%s] - %s\n\n### Added\n- (fill in)\n\n%s' "$(VERSION)" "$$(date +%F)" "$$(cat CHANGELOG.md)" > CHANGELOG.md.tmp
	@mv CHANGELOG.md.tmp CHANGELOG.md
	@echo "Edit CHANGELOG.md, then:"
	@echo "  git add .claude-plugin/plugin.json CHANGELOG.md"
	@echo "  git commit -m 'chore: release v$(VERSION)'"
	@echo "  git tag v$(VERSION)"
	@echo "  git push origin main v$(VERSION)"
	@echo "  gh release create v$(VERSION) --generate-notes"
