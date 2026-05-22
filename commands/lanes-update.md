---
description: Re-sync marker-bounded claude-lanes blocks in CLAUDE.md and re-merge templates/settings.json.fragment.json into .claude/settings.json. Shows diffs for review before applying. Reads claude_lanes_version from .lanes/config.yaml to detect skew.
---

# /lanes-update

You are re-syncing claude-lanes templates into the current project after a plugin upgrade.

## Step 1 — preflight

1. Verify `.lanes/config.yaml` exists; refuse if not (project not initialised — run `/lanes-init`).
2. Read `claude_lanes_version` from `.lanes/config.yaml`. Read `version` from `$CLAUDE_PLUGIN_ROOT/.claude-plugin/plugin.json`. If equal: print "already current", exit.
3. If skew detected, list changed files in plugin templates since the recorded version (diff `$CLAUDE_PLUGIN_ROOT/templates/` against current project's installed blocks).

## Step 2 — CLAUDE.md block re-sync

For each of `claude-lanes:routing` and `claude-lanes:stack-autoload`:

1. Locate the existing block in `CLAUDE.md` via the start/end markers.
2. If the block contains `<!-- claude-lanes:keep -->` anywhere inside, leave it alone and print "preserved (claude-lanes:keep annotation)".
3. Otherwise, replace the block content with the current template content from `$CLAUDE_PLUGIN_ROOT/templates/CLAUDE.md.<block>.md`.
4. Show the diff via `diff -u <old> <new>` before writing.

## Step 3 — settings.json re-merge

Re-run the jq deep merge from Step 3 of `/lanes-init`. If conflicts detected, refuse and print the conflicting keys.

## Step 4 — bump recorded version

Update `claude_lanes_version` in `.lanes/config.yaml` to match plugin manifest.

## Step 5 — summary

Print updated files + suggested commit. Do not commit.
