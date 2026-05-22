<!-- claude-lanes:routing:start -->
## Skill routing — canonical pick per job

When the user's request matches an available skill, invoke it via the Skill tool. **One canonical pick per job. Do not substitute. Do not chain duplicates.**

Trim this table to your project's actual skill inventory. Rows here are examples — keep what applies, delete what doesn't, add your own.

| Job | Canonical skill | Notes |
|-----|-----------------|-------|
| Spawn a new plan + worktree | `/lane-new` (wraps `lane new`) | claude-lanes core |
| Dashboard of active plans | `/lane-status` (wraps `board`) | First run each session |
| Switch into another plan's worktree | `/lane-switch` (wraps `lane switch`) | Prints `cd … && claude` — paste in new terminal |
| Rebase a plan onto main | `/lane-sync` (wraps `lane sync`) | Refuses dirty tree |
| Pause / resume a plan | `/lane-pause` / `/lane-resume` | Flips frontmatter status |
| Land a plan to main | `/lane-land` (wraps `lane land`) | Runs land_check, ff-merge, cleanup |
| Detect lock overlaps across plans | `/lane-locks` (wraps `lane locks`) | Run before lane new |
| Prune landed worktrees | `/lane-gc` (wraps `lane gc`) | Idempotent |
| Audit current worktree health | `/lane-doctor` (wraps `lane doctor`) | Session-start hook also runs this |
| Worktree isolation (fallback) | `superpowers:using-git-worktrees` | When lane-* doesn't fit |
| Write implementation plan | `superpowers:writing-plans` | After brainstorm, before code |
| Execute approved plan | `superpowers:subagent-driven-development` | Default executor |
| TDD discipline during execution | `superpowers:test-driven-development` | Always-on inside a plan |
| Debug / investigate failure | `superpowers:systematic-debugging` | |
| Pre-completion verification | `superpowers:verification-before-completion` | Before any "done" claim |
| Pre-merge code review on a diff | `superpowers:requesting-code-review` | Fresh subagent |
| Save / restore session state | `/context-save` / `/context-restore` | Pair with each other |

### Routing rules

- **No duplicates.** Two skills could fit → table picks one. Do not invoke both.
- **Disabled = disabled.** Skills under `skillOverrides: "off"` in `.claude/settings.json` are not options.
- **When in doubt, invoke the canonical skill.** Cost of a wasted Skill call ≪ picking the wrong tool.
<!-- claude-lanes:routing:end -->
