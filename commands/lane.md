---
description: Run `lane <subcommand>` from within a Claude session. Shorthand for invoking the lane CLI without leaving the assistant context. See `/lane-*` skills for individual verbs.
---

You run a `lane` subcommand. Parse the user's arguments and invoke the CLI via Bash:

```bash
lane $ARGUMENTS
```

If `$ARGUMENTS` is empty, run `lane help`.
