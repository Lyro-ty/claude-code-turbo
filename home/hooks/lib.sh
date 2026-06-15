#!/usr/bin/env bash
# Shared helpers for hooks. Source it near the top of a hook:
#     HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
#     [[ -f "$HOOK_DIR/lib.sh" ]] && . "$HOOK_DIR/lib.sh" || audit() { :; }
#
# audit(): append-only record of notable hook decisions. Its whole purpose is
# visibility — hooks otherwise block and skip silently, which is exactly why
# coverage holes and false positives go unnoticed. Tail the log to see what the
# walls actually stopped:
#     tail -f ~/.claude/logs/hooks.log
#
# Logs BLOCK events only (rare, high-signal); it does NOT log every formatter
# run. Redirect with CLAUDE_HOOK_LOG=/path, or disable with CLAUDE_HOOK_LOG=0.

audit() {
  local level="$1" event="$2" detail="$3"
  local dest="${CLAUDE_HOOK_LOG:-$HOME/.claude/logs/hooks.log}"
  [[ "$dest" == "0" ]] && return 0
  mkdir -p "$(dirname "$dest")" 2>/dev/null || return 0
  printf '%s\t%s\t%s\t%s\n' \
    "$(date '+%Y-%m-%dT%H:%M:%S')" "$level" "$event" "$detail" >> "$dest" 2>/dev/null || true
}
