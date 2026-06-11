#!/usr/bin/env bash
# PreToolUse hook (Bash): block catastrophic commands deterministically.
# CLAUDE.md is advisory; this is a wall. Exit 2 = block with feedback.
set -euo pipefail

INPUT=$(cat)
CMD=$(echo "$INPUT" | jq -r ".tool_input.command // empty")
[[ -z "$CMD" ]] && exit 0

deny() { echo "Blocked by policy: $1" >&2; exit 2; }

# rm -rf on root-ish or home paths
if echo "$CMD" | grep -Eq "rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)[[:space:]]+(/\*?|\\\$HOME/?|~/?)([[:space:]]|$)"; then
  deny "recursive force-delete of / or home"
fi

# Force push to main/master (order-independent: flag and branch anywhere)
if echo "$CMD" | grep -Eq "git[[:space:]]+push" \
   && echo "$CMD" | grep -Eq "(^|[[:space:]])(--force|-f)([[:space:]]|$)" \
   && echo "$CMD" | grep -Eq "(^|[[:space:]]|/)(main|master)([[:space:]]|$|:)"; then
  deny "force push to main/master"
fi

# Hard reset that throws away work on main
if echo "$CMD" | grep -Eq "git[[:space:]]+reset[[:space:]]+--hard[[:space:]]+origin/(main|master)"; then
  deny "hard reset to origin/main discards local work — confirm with the user first"
fi

# Piping the internet straight into a shell
if echo "$CMD" | grep -Eq "(curl|wget)[[:space:]]+[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba)?sh"; then
  deny "curl|sh installs are not allowed — download, inspect, then run"
fi

# chmod 777
if echo "$CMD" | grep -Eq "chmod[[:space:]]+(-R[[:space:]]+)?777"; then
  deny "chmod 777 — use the narrowest permission that works"
fi

exit 0
