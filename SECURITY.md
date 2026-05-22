# Security policy

## Reporting a vulnerability

If you discover a security issue in claude-lanes, please open a private security advisory via GitHub:

  https://github.com/savvaskoualis/claude-lanes/security/advisories/new

Or contact the maintainer at https://github.com/savvaskoualis.

Please do not file public issues for security problems.

## Scope of "security"

claude-lanes runs as your local user, in your local git repos, with your local credentials. We treat as security-relevant:

- Any path-traversal / code-injection that escapes the project directory.
- Any command in the codebase that makes a network call outside of user-invoked operations.
- Any state that persists secrets in plaintext outside `.lanes/state/` (which is gitignored).

We do **not** treat as security-relevant:

- Risks intrinsic to git, bash, or the `claude` CLI itself.
- User-controlled `land_check_command` or `dispatch` task files (you provide them, you trust them).
