#!/usr/bin/env bash
#
# claude-code-turbo installer
# Copies home/ into ~/.claude/, backing up anything it would overwrite.
# Safe to run repeatedly. Use --dry-run to preview.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO_DIR/home"
DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
BACKUP="$DEST/backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=false

[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

say()  { printf '\033[36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[33m  ! %s\033[0m\n' "$*"; }

# --- Preflight checks -------------------------------------------------------
command -v claude >/dev/null 2>&1 || warn "claude not found on PATH (install: https://code.claude.com/docs/en/setup)"
command -v jq     >/dev/null 2>&1 || warn "jq not found — hooks and status line need it (apt install jq / brew install jq)"
command -v ruff   >/dev/null 2>&1 || warn "ruff not found — format hook will silently skip (pip install ruff)"

say "Installing from $SRC to $DEST"
$DRY_RUN && say "(dry run — no changes will be made)"

# --- settings.json merge warning --------------------------------------------
# We do NOT silently merge JSON. If you already have a settings.json, we back
# it up and install ours; diff the backup afterward and re-add what you need.
if [[ -f "$DEST/settings.json" ]]; then
  warn "Existing settings.json found — it will be backed up to $BACKUP"
  warn "Diff it afterward: diff $BACKUP/settings.json $DEST/settings.json"
fi

# --- Copy with backup --------------------------------------------------------
install_file() {
  local rel="$1"
  local src="$SRC/$rel"
  local dst="$DEST/$rel"

  if $DRY_RUN; then
    if [[ -e "$dst" ]] && ! cmp -s "$src" "$dst"; then
      echo "  would update: $rel (existing backed up)"
    elif [[ ! -e "$dst" ]]; then
      echo "  would create: $rel"
    fi
    return
  fi

  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" ]] && ! cmp -s "$src" "$dst"; then
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -p "$dst" "$BACKUP/$rel"
  fi
  cp -p "$src" "$dst"
  echo "  installed: $rel"
}

( cd "$SRC" && find . -type f -printf '%P\n' ) | while read -r rel; do
  install_file "$rel"
done

# --- Permissions -------------------------------------------------------------
if ! $DRY_RUN; then
  chmod +x "$DEST"/statusline.sh "$DEST"/hooks/*.sh
  say "Made scripts executable"
fi

say "Done."
say "Open a new 'claude' session and run /hooks and /memory to verify everything loaded."
[[ -d "$BACKUP" ]] && say "Backups saved to: $BACKUP" || true
