#!/usr/bin/env bash
# Cross-platform desktop notification (macOS osascript / Linux notify-send).
# macOS note: if nothing appears, grant Script Editor notification permission
# (System Settings > Notifications > Script Editor > Allow).
TITLE="Claude Code"
MSG="${1:-Needs your attention}"
if command -v osascript >/dev/null 2>&1; then
  osascript -e "display notification \"$MSG\" with title \"$TITLE\"" 2>/dev/null
elif command -v notify-send >/dev/null 2>&1; then
  notify-send "$TITLE" "$MSG"
fi
exit 0
