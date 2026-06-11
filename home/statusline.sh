#!/usr/bin/env bash
# Status line: [Model] dir (branch) | ▓▓▓░░ 34% ctx | $0.42
# Receives session JSON on stdin from Claude Code.
# Docs: https://code.claude.com/docs/en/statusline
set -euo pipefail

input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name // "Claude"')
DIR=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // "?"')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0' | xargs printf '%.2f' 2>/dev/null || echo "0.00")

# Git branch (cheap: read .git/HEAD instead of forking git)
BRANCH=""
d="$DIR"
while [[ "$d" != "/" && -n "$d" ]]; do
  if [[ -f "$d/.git/HEAD" ]]; then
    BRANCH=$(sed -n 's|ref: refs/heads/||p' "$d/.git/HEAD")
    [[ -z "$BRANCH" ]] && BRANCH="detached"
    break
  fi
  d=$(dirname "$d")
done

# Color the context gauge: green <50, yellow <75, red >=75
if   (( PCT < 50 )); then C='\033[32m'
elif (( PCT < 75 )); then C='\033[33m'
else                      C='\033[31m'
fi
R='\033[0m'

# 10-segment bar
FILLED=$(( PCT / 10 ))
BAR=""
for ((i=0; i<10; i++)); do
  if (( i < FILLED )); then BAR+="▓"; else BAR+="░"; fi
done

GIT=""
[[ -n "$BRANCH" ]] && GIT=" (${BRANCH})"

printf '[%s] 📁 %s%s | %b%s %s%%%b ctx | $%s\n' \
  "$MODEL" "${DIR##*/}" "$GIT" "$C" "$BAR" "$PCT" "$R" "$COST"
