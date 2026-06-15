#!/usr/bin/env bash
# PostToolUse hook (Edit|Write): auto-format the edited file by language.
# Deterministic formatting beats asking the model to "remember to format".
#
# Dispatches on file extension. Every formatter is guarded by `command -v`, so a
# language whose tool isn't installed is a silent no-op — this hook must never
# turn a successful edit into an error. Formatting commands are best-effort
# (|| true): a parse error mid-edit shouldn't surface as a hook failure.
#
# Replaces the old python-only format-python.sh.
set -euo pipefail

INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r ".tool_input.file_path // empty")
[[ -n "$FILE" && -f "$FILE" ]] || exit 0

have() { command -v "$1" >/dev/null 2>&1; }

case "$FILE" in
  *.py)
    if have ruff; then
      ruff format --quiet "$FILE" 2>/dev/null || true
      ruff check --fix --quiet "$FILE" 2>/dev/null || true
    fi
    ;;
  *.sh|*.bash)
    # No -i flag: shfmt honours .editorconfig when present, defaults otherwise.
    have shfmt && { shfmt -w "$FILE" 2>/dev/null || true; }
    ;;
  *.js|*.jsx|*.mjs|*.cjs|*.ts|*.tsx|*.json|*.jsonc|*.css|*.scss|*.less|*.vue|*.yaml|*.yml)
    if have prettier; then
      prettier --write "$FILE" 2>/dev/null || true
    elif have npx; then
      npx --no-install prettier --write "$FILE" 2>/dev/null || true
    fi
    ;;
  *.go)
    have gofmt && { gofmt -w "$FILE" 2>/dev/null || true; }
    have goimports && { goimports -w "$FILE" 2>/dev/null || true; }
    ;;
  *.rs)
    have rustfmt && { rustfmt "$FILE" 2>/dev/null || true; }
    ;;
esac
exit 0
