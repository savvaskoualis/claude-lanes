---
description: Diff this project's claude-lanes template blocks against the plugin's, surface project-local additions as candidates to upstream into the plugin. Read-only output — you review and decide what to PR.
---

# /lanes-capture

You are auditing what this project has added to its claude-lanes blocks that might belong upstream in the plugin.

## Step 1 — diff

For each block in `CLAUDE.md` between `claude-lanes:*:start` and `claude-lanes:*:end`:

1. Read the block from `CLAUDE.md`.
2. Read the corresponding template from `$CLAUDE_PLUGIN_ROOT/templates/CLAUDE.md.<block>.md`.
3. Diff line-by-line. Surface lines present in project but absent in template — those are candidates to upstream.

Same for `.claude/settings.json` vs `templates/settings.json.fragment.json` (focus on `skillOverrides`, `hooks` — any additions).

## Step 2 — categorise

For each diff hunk, classify:

- **Project-specific** (mentions project name, internal tools, domain rules) → keep local, do not upstream.
- **Reusable** (skill-routing row for a widely-used plugin, hook for a generic concern) → upstream candidate.

## Step 3 — output

Print a structured report:

```
=== upstream candidates ===
File: templates/CLAUDE.md.routing-block.md
+ | Auth/RLS change | superpowers:requesting-code-review | ... |

=== project-specific (keep local) ===
File: CLAUDE.md
- Reference to project's internal docs site

=== suggested next action ===
For upstream candidates, open a PR against github.com/savvaskoualis/claude-lanes:
  cd ~/projects/claude-lanes
  git checkout -b feat/<short-description>
  # apply the diffs shown above
  git commit -m '...'
  git push -u origin feat/<short-description>
  gh pr create
```

Read-only — do not modify the plugin from this command.
