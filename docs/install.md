# Install

## Dependencies

| Dep | Min version | Install |
|-----|-------------|---------|
| bash | 4.0 | macOS: `brew install bash` (default 3.2 too old). Linux: included. |
| git | 2.30 | OS package manager. |
| jq | any recent | `brew install jq` / `apt install jq`. |
| yq | v4 (mikefarah) | `brew install yq` / https://github.com/mikefarah/yq/releases. NOT kislyuk/yq. |
| claude CLI | latest | Optional — required only for `/lanes-*` slash skills and `dispatch`. |

> **macOS note on bash:** The system bash at `/bin/bash` is 3.2 (2007). claude-lanes uses associative arrays and `mapfile`, both requiring 4.0+. After `brew install bash`, update your shell or invoke scripts explicitly with `/opt/homebrew/bin/bash`.

> **yq version warning:** There are two incompatible tools named `yq`. claude-lanes requires [mikefarah/yq](https://github.com/mikefarah/yq) (v4+), which uses `yq '.key'` syntax. The kislyuk/yq wrapper around `jq` uses different syntax and will produce silent wrong results. Run `yq --version` and confirm it reports `mikefarah/yq`.

## Clone + install

```bash
git clone https://github.com/savvaskoualis/claude-lanes.git ~/projects/claude-lanes
cd ~/projects/claude-lanes
./install.sh
```

By default symlinks `bin/{lane,board,dispatch,deferred}` into `~/.local/bin/`. Override with `--prefix DIR` or `LANES_BIN_DIR=/path`. Ensure your shell `PATH` includes the target.

Verify:

```bash
lane --help
```

## Enable as Claude Code plugin

Per Claude Code's plugin enablement workflow, add `claude-lanes` to your machine's plugin sources (typically `~/.claude/plugins/marketplaces/` — see Claude Code docs). In any project's `.claude/settings.json`:

```json
"enabledPlugins": { "claude-lanes": true }
```

This is also done automatically by `/lanes-init`.

## Uninstall

```bash
~/projects/claude-lanes/install.sh --uninstall
```

Removes only the symlinks. To fully remove, delete the cloned repo.
