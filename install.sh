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
LINK=false
VERIFY=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --link)    LINK=true ;;
    --verify)  VERIFY=true ;;
    *) echo "unknown option: $arg (valid: --dry-run, --link, --verify)" >&2; exit 1 ;;
  esac
done

say()  { printf '\033[36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[33m  ! %s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31m✗ %s\033[0m\n' "$*"; }

# --- Doctor: is the installed config actually healthy? ----------------------
# Catches the failures a fresh session would otherwise hit: missing jq, invalid
# settings.json, non-executable hooks, a statusline that errors on real input.
do_verify() {
  local fails=0
  say "Verifying install at $DEST"

  if command -v jq >/dev/null 2>&1; then ok "jq present"
  else bad "jq missing — hooks and statusline need it"; fails=$((fails + 1)); fi

  if [[ -f "$DEST/settings.json" ]]; then
    if command -v jq >/dev/null 2>&1 && jq empty "$DEST/settings.json" 2>/dev/null; then
      ok "settings.json parses"
    else bad "settings.json is missing or invalid JSON"; fails=$((fails + 1)); fi
  else bad "settings.json not found at $DEST"; fails=$((fails + 1)); fi

  # Skills are user-config (installed here); hooks/agents are plugin-shipped.
  if compgen -G "$DEST/skills/*/SKILL.md" >/dev/null; then ok "skills installed"
  else bad "no skills found under $DEST/skills/ (run install.sh)"; fails=$((fails + 1)); fi

  # Hook scripts live in the repo and ship via the plugin — verify they're
  # executable at the source so the plugin can run them.
  for h in "$REPO_DIR"/home/hooks/*.sh; do
    [[ -e "$h" ]] || continue
    [[ "$(basename "$h")" == "lib.sh" ]] && continue   # sourced, not executed
    if [[ -x "$h" ]]; then ok "executable: home/hooks/$(basename "$h")"
    else bad "not executable: home/hooks/$(basename "$h") (chmod +x it)"; fails=$((fails + 1)); fi
  done

  if [[ -x "$DEST/statusline.sh" ]]; then
    local sample='{"model":{"display_name":"Test"},"workspace":{"current_dir":"/tmp/x"},"context_window":{"used_percentage":12},"cost":{"total_cost_usd":0.12}}'
    if echo "$sample" | "$DEST/statusline.sh" >/dev/null 2>&1; then ok "statusline runs on sample input"
    else bad "statusline.sh errored on sample input"; fails=$((fails + 1)); fi
  else bad "statusline.sh missing or not executable"; fails=$((fails + 1)); fi

  # Behavioural test of the safety hooks (authoritative source in the repo).
  if [[ -f "$REPO_DIR/tests/test-hooks.sh" ]]; then
    if bash "$REPO_DIR/tests/test-hooks.sh" >/dev/null 2>&1; then ok "hook test suite passes"
    else bad "hook test suite FAILED — run: bash $REPO_DIR/tests/test-hooks.sh"; fails=$((fails + 1)); fi
  fi

  # Formatters are optional — report, don't fail.
  # Plugin manifests must be valid JSON (the hooks+agents ship through them).
  for m in "$REPO_DIR/.claude-plugin/plugin.json" "$REPO_DIR/.claude-plugin/marketplace.json"; do
    if [[ -f "$m" ]] && command -v jq >/dev/null 2>&1 && jq empty "$m" 2>/dev/null; then
      ok "valid: $(basename "$m")"
    else bad "invalid or missing: $m"; fails=$((fails + 1)); fi
  done

  for t in ruff shfmt prettier gofmt rustfmt; do
    command -v "$t" >/dev/null 2>&1 && ok "formatter present: $t" || warn "formatter not installed (optional): $t"
  done

  echo
  warn "Reminder: hooks + review subagents come from the plugin — '/plugin install claude-code-turbo@claude-code-turbo'."
  if (( fails == 0 )); then say "Healthy: all required checks passed."; return 0
  else warn "$fails required check(s) failed — see above."; return 1; fi
}

if $VERIFY; then
  do_verify
  exit $?
fi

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

  # In link mode, settings.json is still COPIED, never symlinked:
  # Claude Code rewrites settings.json itself (plugin installs, /statusline),
  # and atomic rewrites replace a symlink with a plain file, silently breaking
  # the link. Every other file is safe to link.
  local mode="copy"
  if $LINK && [[ "$rel" != "settings.json" ]]; then mode="link"; fi

  if $DRY_RUN; then
    if [[ "$mode" == "link" && -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      :  # already linked correctly
    elif [[ -e "$dst" || -L "$dst" ]] && ! cmp -s "$src" "$dst" 2>/dev/null; then
      echo "  would $mode (backing up existing): $rel"
    elif [[ ! -e "$dst" && ! -L "$dst" ]]; then
      echo "  would $mode: $rel"
    fi
    return
  fi

  mkdir -p "$(dirname "$dst")"

  if [[ "$mode" == "link" ]]; then
    # Already pointing at the repo? Nothing to do.
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      return
    fi
    # Back up a real file (not a stale symlink) before replacing it.
    if [[ -f "$dst" && ! -L "$dst" ]]; then
      mkdir -p "$BACKUP/$(dirname "$rel")"
      cp -p "$dst" "$BACKUP/$rel"
    fi
    rm -f "$dst"
    ln -s "$src" "$dst"
    echo "  linked: $rel"
  else
    if [[ -f "$dst" && ! -L "$dst" ]] && ! cmp -s "$src" "$dst"; then
      mkdir -p "$BACKUP/$(dirname "$rel")"
      cp -p "$dst" "$BACKUP/$rel"
    fi
    [[ -L "$dst" ]] && rm -f "$dst"   # replacing an old link with a copy
    cp -p "$src" "$dst"
    echo "  installed: $rel"
  fi
}

 ( cd "$SRC" && find . -type f | sed 's|^./||' ) | while read -r rel; do
  # hooks/ and agents/ ship via the plugin (/plugin install), not as user
  # config — keeping them out avoids double-wired hooks firing twice.
  case "$rel" in
    hooks/*|agents/*) continue ;;
  esac
  install_file "$rel"
done

# --- Permissions -------------------------------------------------------------
# statusline.sh is installed; the hook scripts stay in the repo (the plugin
# ships them) but still need +x so the plugin can execute them.
if ! $DRY_RUN; then
  chmod +x "$SRC"/statusline.sh "$SRC"/hooks/*.sh
  say "Made scripts executable"
fi

say "Done. This installed the user-config half (CLAUDE.md, settings, statusline, rules, skills)."
say "Hooks + review subagents ship as a plugin — install them with:"
say "  /plugin marketplace add $REPO_DIR    (then)    /plugin install claude-code-turbo@claude-code-turbo"
say "Verify everything with: $REPO_DIR/install.sh --verify"
[[ -d "$BACKUP" ]] && say "Backups saved to: $BACKUP" || true
