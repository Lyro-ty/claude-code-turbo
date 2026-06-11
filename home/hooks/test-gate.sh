#!/usr/bin/env bash
# Stop hook: the verification gate.
#
# Claude cannot end its turn until the project's gate command passes.
# This converts "please run the tests" (advisory) into "the turn does not
# end until tests pass" (deterministic).
#
# OPT-IN PER PROJECT: this hook does nothing unless the project contains
# .claude/gate.cmd — a one-line file with the verification command, e.g.:
#     uv run pytest -x -q
# Run /gate in a session to have Claude set it up for you.
#
# SAFETY VALVES (so the gate can never lock you out of your session):
#   1. We block at most MAX_ATTEMPTS times per session, tracked in /tmp.
#   2. Claude Code itself force-ends the turn after 8 consecutive blocks.
#   3. Delete .claude/gate.cmd (or `mv` it aside) to disable instantly.
set -uo pipefail

INPUT=$(cat)
CWD=$(echo "$INPUT" | jq -r '.cwd // empty')
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')

GATE_FILE="$CWD/.claude/gate.cmd"
[[ -f "$GATE_FILE" ]] || exit 0          # not opted in: do nothing

GATE_CMD=$(head -1 "$GATE_FILE")
[[ -n "$GATE_CMD" ]] || exit 0

MAX_ATTEMPTS=3
COUNTER="/tmp/claude-gate-${SESSION_ID}.count"
ATTEMPTS=$(cat "$COUNTER" 2>/dev/null || echo 0)

# Run the gate from the project directory, capture combined output.
# (macOS has no `timeout` unless coreutils is installed, so fall back gracefully.)
if command -v timeout >/dev/null 2>&1; then
  OUTPUT=$(cd "$CWD" && timeout 300 bash -c "$GATE_CMD" 2>&1)
elif command -v gtimeout >/dev/null 2>&1; then
  OUTPUT=$(cd "$CWD" && gtimeout 300 bash -c "$GATE_CMD" 2>&1)
else
  OUTPUT=$(cd "$CWD" && bash -c "$GATE_CMD" 2>&1)
fi
STATUS=$?

if [[ $STATUS -eq 0 ]]; then
  rm -f "$COUNTER"                        # pass: reset and allow stop
  exit 0
fi

if (( ATTEMPTS >= MAX_ATTEMPTS )); then
  rm -f "$COUNTER"
  # Give up gracefully: let the turn end, but tell the user why.
  echo "Gate still failing after $MAX_ATTEMPTS fix attempts — letting Claude stop. Run '$GATE_CMD' manually." >&2
  exit 0
fi

echo $(( ATTEMPTS + 1 )) > "$COUNTER"

# Block the stop and hand Claude the evidence. Last 30 lines is usually
# the failing assertion; full output would waste context.
TAIL=$(echo "$OUTPUT" | tail -30)
jq -n --arg cmd "$GATE_CMD" --arg out "$TAIL" --arg n "$(( ATTEMPTS + 1 ))" --arg max "$MAX_ATTEMPTS" '{
  decision: "block",
  reason: ("The verification gate failed (attempt \($n)/\($max)). Command: `\($cmd)`. Fix the ROOT CAUSE — do not skip, mock away, or delete failing tests. Then the gate will re-run automatically.\n\nOutput (last 30 lines):\n\($out)")
}'
exit 0
