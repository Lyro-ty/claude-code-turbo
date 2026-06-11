#!/usr/bin/env bash
# Fan-out: run a Claude prompt across many files in parallel-ish batches.
#
# Usage:
#   1. Generate the file list (use Claude for this):
#        claude -p "list every file that needs X, one path per line" > files.txt
#   2. Test the prompt on 2-3 files, refine it, then:
#        ./scripts/fanout.sh files.txt "Migrate {} from argparse to click. Run its tests. Print OK or FAIL."
#
# {} in the prompt is replaced with each file path.
# --allowedTools is the blast-radius control for unattended runs.
set -euo pipefail

LIST="${1:?usage: fanout.sh <file-list> <prompt with {}>}"
PROMPT="${2:?usage: fanout.sh <file-list> <prompt with {}>}"
ALLOWED="${ALLOWED_TOOLS:-Edit,Bash(uv run pytest*),Bash(uv run ruff*)}"
JOBS="${JOBS:-3}"
LOG_DIR="fanout-logs/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$LOG_DIR"

run_one() {
  local f="$1"
  local safe="${f//\//_}"
  local p="${PROMPT//\{\}/$f}"
  if claude -p "$p" --allowedTools "$ALLOWED" > "$LOG_DIR/$safe.log" 2>&1; then
    echo "OK   $f"
  else
    echo "FAIL $f  (see $LOG_DIR/$safe.log)"
  fi
}
export -f run_one
export PROMPT ALLOWED LOG_DIR

xargs -P "$JOBS" -I {} bash -c "run_one {}" < "$LIST"
echo "Logs: $LOG_DIR"
