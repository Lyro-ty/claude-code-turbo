#!/usr/bin/env bash
# One-time power-user setup: code intelligence + integration plugins.
# Run AFTER install.sh. Each step is independent; skip what you do not need.
set -uo pipefail
say() { printf "\033[36m==>\033[0m %s\n" "$*"; }

# 1. Python language server (gives Claude post-edit type diagnostics + symbol nav)
if ! command -v pyright-langserver >/dev/null 2>&1; then
  say "Installing pyright (language server binary)"
  npm install -g pyright 2>/dev/null || pip install pyright || say "Install pyright manually: npm i -g pyright"
fi

# 2. Plugins from the official Anthropic marketplace.
#    Run these inside a Claude Code session (or via the CLI shown):
say "Now install plugins. In a Claude Code session, run:"
cat << "PLUGINS"
  /plugin install pyright-lsp@claude-plugins-official   # post-edit type errors, go-to-def
  /plugin install github@claude-plugins-official        # GitHub MCP, pairs with gh CLI
  # Optional, per project needs:
  #   /plugin install atlassian@claude-plugins-official  # Jira/Confluence MCP
  #   /plugin install sentry@claude-plugins-official     # error monitoring MCP
  # Then: /reload-plugins
PLUGINS

# 3. GitHub Actions (per repo): inside a session in that repo, run:
say "Per repo CI: run /install-github-app inside the repo, then commit"
say "  optional/github-actions/claude.yml (to .github/workflows/) and optional/REVIEW.md"

# 4. Agent teams (experimental) opt-in, if you want multi-session coordination:
say "Optional: enable agent teams with: export CLAUDE_CODE_ENABLE_AGENT_TEAMS=1"
