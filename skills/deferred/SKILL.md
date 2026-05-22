---
name: deferred
description: Use when the user wants to manage the engineering deferred-items ledger. Wraps `deferred <new|index> [args]` — creates per-entry markdown files under docs/deferred/ and regenerates the index. Safe for parallel use: each entry is its own file, avoiding merge conflicts.
---

# /deferred

Manage the engineering deferred-items ledger.

## When to use

User says any of: "add a deferred item", "log this as deferred", "file a deferred", "what's in deferred?", "show deferred index", "deferred new", "deferred index", or invokes `/deferred` directly.

## How

Invoke via Bash:

```bash
deferred new <id> <title>
```

Or to regenerate the index:

```bash
deferred index
```

- `<id>`: kebab-case identifier, e.g. `glob-match-locks`. Must be unique.
- `<title>`: human-readable title for the deferred item.
- `new` creates `docs/deferred/<id>.md` from the deferred-entry template and regenerates `docs/deferred.md`.
- `index` regenerates `docs/deferred.md` from existing entry files (idempotent).

If the user wants to add an item but hasn't provided `<id>` or `<title>`, ask for the missing parts.

## What it produces

`deferred new`:
- Creates `docs/deferred/<id>.md` with frontmatter (id, title, date, status: open) and empty sections (Why deferred, What we'd do, When to revisit).
- Regenerates `docs/deferred.md` index.
- Prints the new file path.

`deferred index`:
- Reads all `docs/deferred/*.md` files.
- Regenerates `docs/deferred.md` with a table of all entries.

## Refusal modes

- `<id>` already exists → error; pick a unique id.
- `<id>` fails validation (not kebab-case) → error.

## Related

- Deferred items are per-file → multiple plans can file items in parallel without conflict.
- After filing: fill in the "Why deferred", "What we'd do", "When to revisit" sections in the created file.
- Commit the new entry file along with the regenerated index.
- `docs/deferred.md` is a generated index — do not edit by hand.
