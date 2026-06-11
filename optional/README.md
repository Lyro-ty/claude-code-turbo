# Optional add-ons

Nothing in this folder is needed for the core workflow. Pull a piece in only
when a specific project earns it. Each is a copy-paste, not a dependency.

| Add-on | When a project earns it | How to add |
|---|---|---|
| `github-actions/claude.yml` | You want `@claude` responding to issues/PRs in that repo | Copy to `.github/workflows/claude.yml`, then run `/install-github-app` in a session there |
| `REVIEW.md` | That repo uses GitHub Code Review and the default findings are noisy | Copy to repo root, fill in the 2-3 project invariants |
| `mcp-pairing-skills/jira-conventions/` | You've connected an MCP server (Jira, DB, Sentry...) and want Claude to use it by your conventions | Copy into `.claude/skills/`, rename and fill in |

Everything else power-related (gate, LSP, fan-out, fleets) is already either
dormant-by-default in the global config or a standalone script in `scripts/`.
See docs/POWER.md.
