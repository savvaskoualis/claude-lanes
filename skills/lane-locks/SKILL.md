---
name: lane-locks
description: Use when the user wants to check for file-lock overlaps between active plans before starting new work. Wraps `lane locks` — reads the locks fields from all active plan frontmatter and prints any overlapping entries. Safe to run any time; read-only.
---

# /lane-locks

Print active locks and flag overlaps across active plans.

## When to use

User says any of: "check for lock overlaps", "do any plans conflict?", "check locks", "will this plan collide?", "lane locks", or invokes `/lane-locks` directly. Run before spawning any new plan with `/lane-new`.

## How

Invoke via Bash:

```bash
lane locks
```

## What it produces

- If no overlaps: `OK no literal lock overlaps across N active plan(s)`.
- If overlaps exist: lists each overlapping glob entry and which plans claim it, e.g.:

```
overlap src/shared/config.ts
  feature-a  <->  feature-b
2 overlap(s) detected — resolve by splitting the plan, narrowing locks, or merging serially
```

Current implementation: literal-string match only. Two globs that both match the same file but differ in string content will not be flagged. Future: glob-match against filesystem.

## Refusal modes

- No refusal modes. Read-only, always safe to run.

## Related

- Run before `/lane-new` to catch collisions early.
- Resolve overlaps by: splitting plans (narrow locks), serialising (add `depends_on:`), or merging the plans.
- `/lane-doctor` also checks overlaps and surfaces them as WARN lines.
- Fill `locks:` in plan frontmatter honestly — anything your plan may create / modify / delete.
