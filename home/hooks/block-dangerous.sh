#!/usr/bin/env bash
# PreToolUse hook (Bash): block catastrophic commands deterministically.
# CLAUDE.md is advisory; this is a wall. Exit 2 = block with feedback.
#
# Scope (deliberate): this wall stops the *irreversible, machine-or-home-wide*
# class of mistakes — wiping the filesystem/home/system dirs, overwriting raw
# disks, reformatting, fork bombs, force-pushing main. It is NOT a sandbox and
# does NOT try to catch every destructive command. In particular, `rm -rf` of a
# *relative path* or a *home subpath* (e.g. ~/projects, ~/.cache/x) is allowed
# on purpose: it's indistinguishable from legitimate cleanup, and blocking it
# would train you to ignore the wall. Catch those in review, not here.
#
# Tested by tests/test-hooks.sh — add a case there before changing a rule.
set -euo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
[[ -f "$HOOK_DIR/lib.sh" ]] && . "$HOOK_DIR/lib.sh" || audit() { :; }

INPUT=$(cat)
CMD=$(echo "$INPUT" | jq -r ".tool_input.command // empty")
[[ -z "$CMD" ]] && exit 0

# Quote-stripped copy for path matching: `rm -rf "/etc"` must trip the same wall
# as `rm -rf /etc`. Quoting a path is ordinary, not an evasion.
CMD_DQ=${CMD//\"/}
CMD_DQ=${CMD_DQ//\'/}

deny()  { audit BLOCK dangerous-command "$1 :: $CMD"; echo "Blocked by policy: $1" >&2; exit 2; }
has()   { echo "$CMD" | grep -Eq "$1"; }
hasdq() { echo "$CMD_DQ" | grep -Eq "$1"; }

# --- Catastrophic recursive delete ------------------------------------------
# Recursive flag present (-r / -R / -rf / -fr / --recursive), force optional:
# `rm -r /etc` is just as final as `rm -rf /etc`.
rm_recursive() {
  has '(^|[^[:alnum:]_./])rm([[:space:]])' \
    && { has '(^|[[:space:]])-[[:alnum:]]*[rR]' || has '(^|[[:space:]])--recursive'; }
}
# Targets we will not let an agent recursively delete: filesystem root, the home
# directory itself (bare, not subpaths), and critical system directories on both
# Linux and macOS.
catastrophic_target() {
  hasdq '(^|[[:space:]])(/|/\*|~|~/|\$HOME|\$HOME/|\$\{HOME\}/?)([[:space:]]|$)' \
    || hasdq '(^|[[:space:]])/(bin|boot|dev|etc|lib|lib32|lib64|libx32|opt|proc|root|run|sbin|srv|sys|usr|var|home|System|Library|Applications|Volumes|private|Users)([/[:space:]]|$)'
}
if rm_recursive && catastrophic_target; then
  deny "recursive delete of filesystem root, home, or a system directory"
fi

# --- Overwriting raw disks / reformatting -----------------------------------
if has '(of=|>[[:space:]]*)/dev/(sd|hd|nvme|vd|mmcblk|disk|rdisk)'; then
  deny "writing directly to a block device destroys the disk"
fi
if has '(^|[[:space:]])(mkfs|mke2fs|newfs)([.[:space:]]|$)'; then
  deny "reformatting a filesystem"
fi

# --- Fork bomb ---------------------------------------------------------------
if has ':\(\)[[:space:]]*\{' && has ':\|:[[:space:]]*&'; then
  deny "fork bomb"
fi

# --- Mass deletion via find --------------------------------------------------
if has '(^|[[:space:]])find[[:space:]]' && { has '[[:space:]]-delete([[:space:]]|$)' || has '-exec(dir)?[[:space:]]+rm[[:space:]]'; }; then
  deny "find -delete / -exec rm can wipe a tree irreversibly — narrow it or run it yourself"
fi

# --- git clean that discards untracked/ignored work --------------------------
if has 'git[[:space:]]+clean([[:space:]]|$)' && has '(^|[[:space:]])-[[:alnum:]]*f' && has '(^|[[:space:]])-[[:alnum:]]*[dx]'; then
  deny "git clean -fd/-fdx deletes untracked (and ignored) files — confirm with the user first"
fi

# --- Force push to main/master (flag and branch in any order) ----------------
if has 'git[[:space:]]+push' \
   && has '(^|[[:space:]])(--force|-f|--force-with-lease)([[:space:]]|$)' \
   && has '(^|[[:space:]]|/)(main|master)([[:space:]]|$|:)'; then
  deny "force push to main/master"
fi

# --- Hard reset that throws away work on main --------------------------------
if has 'git[[:space:]]+reset[[:space:]]+--hard[[:space:]]+origin/(main|master)'; then
  deny "hard reset to origin/main discards local work — confirm with the user first"
fi

# --- Piping the internet straight into a shell -------------------------------
if has '(curl|wget)[[:space:]]+[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z|k|c)?sh'; then
  deny "curl|sh installs are not allowed — download, inspect, then run"
fi

# --- Over-permissive chmod ---------------------------------------------------
if has 'chmod[[:space:]]+(-R[[:space:]]+)?(777|a\+rwx|0777)'; then
  deny "chmod 777 — use the narrowest permission that works"
fi

exit 0
