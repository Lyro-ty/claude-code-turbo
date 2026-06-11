#!/usr/bin/env bash
# PreToolUse hook (Edit|Write): block edits to sensitive or generated files.
# Exit 2 = block; stderr becomes Claude's feedback so it can adjust.
set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r ".tool_input.file_path // empty")
[[ -z "$FILE_PATH" ]] && exit 0

PROTECTED_PATTERNS=(
  ".env"
  ".git/"
  "package-lock.json"
  "uv.lock"
  "poetry.lock"
  "id_rsa"
  ".pem"
  "secrets"
)

for pattern in "${PROTECTED_PATTERNS[@]}"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "Blocked: '$FILE_PATH' matches protected pattern '$pattern'. Ask the user to change this file manually." >&2
    exit 2
  fi
done

exit 0
