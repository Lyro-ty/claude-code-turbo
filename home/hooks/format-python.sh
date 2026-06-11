#!/usr/bin/env bash
# PostToolUse hook (Edit|Write): auto-format Python files with ruff.
# Deterministic formatting beats asking the model to "remember to format".
set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r ".tool_input.file_path // empty")

[[ "$FILE_PATH" == *.py ]] || exit 0
[[ -f "$FILE_PATH" ]] || exit 0
command -v ruff >/dev/null 2>&1 || exit 0

ruff format --quiet "$FILE_PATH" 2>/dev/null || true
ruff check --fix --quiet "$FILE_PATH" 2>/dev/null || true
exit 0
