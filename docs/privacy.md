# Privacy

claude-lanes is a local-only tool.

- **No telemetry.** No usage data is collected or sent anywhere.
- **No network calls** except what your own commands trigger (e.g. `git push`, `claude` SDK calls inside `dispatch`).
- **All state is local** under `<project>/.lanes/state/`.

If you find any network call in this codebase that doesn't originate from a user-invoked command, please report it as a security issue (see SECURITY.md).
