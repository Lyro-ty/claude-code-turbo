#!/usr/bin/env bash
# Spin up Claude Code config in any repo: one command, four small files.
#   ./new-project.sh /path/to/repo
# Then inside a session there, run /init to refine CLAUDE.md from the codebase.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:?usage: new-project.sh /path/to/repo}"
[[ -d "$TARGET" ]] || { echo "not a directory: $TARGET" >&2; exit 1; }

for f in CLAUDE.md .claude/settings.json .claude/rules/testing.md; do
  if [[ -e "$TARGET/$f" ]]; then
    echo "skip (exists): $f"
  else
    mkdir -p "$TARGET/$(dirname "$f")"
    cp "$REPO_DIR/project-template/$f" "$TARGET/$f"
    echo "created: $f"
  fi
done

echo
echo "Done. Next: cd $TARGET && claude, then run /init to tailor CLAUDE.md."
echo "Optional add-ons (CI, REVIEW.md, MCP skills): see $REPO_DIR/optional/"
