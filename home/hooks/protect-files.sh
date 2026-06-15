#!/usr/bin/env bash
# PreToolUse hook (Edit|Write): block edits to sensitive or generated files.
# Exit 2 = block; stderr becomes Claude's feedback so it can adjust.
#
# Matches on the BASENAME and on path components, with glob patterns — not loose
# substring matching. That distinction matters: the old substring approach
# blocked `.env.example` (a template you *want* edited) and any path merely
# containing the word "secrets" (e.g. src/secrets_manager/util.py). False
# positives like those train you to override the hook, which defeats it.
#
# Tested by tests/test-hooks.sh — add a case there before changing a rule.
set -euo pipefail
# nocasematch only — case patterns use plain `|` alternation, not extglob, so the
# script parses correctly under `bash -n` and shells that parse ahead of execution.
shopt -s nocasematch

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
[[ -f "$HOOK_DIR/lib.sh" ]] && . "$HOOK_DIR/lib.sh" || audit() { :; }

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r ".tool_input.file_path // empty")
[[ -z "$FILE_PATH" ]] && exit 0

base="${FILE_PATH##*/}"

deny() {
  audit BLOCK protected-file "$FILE_PATH :: $1"
  echo "Blocked: '$FILE_PATH' $1. Ask the user to change this file manually." >&2
  exit 2
}

# --- Explicit allowlist: editable templates that only LOOK sensitive ---------
# Example/sample/template env files are meant to be edited and committed.
case "$base" in
  .env.example|.env.sample|.env.template|.env.dist|.env.defaults|env.example|\
  *.env.example|*.env.sample|*.env.template)
    exit 0 ;;
esac

# --- Writing into git internals ---------------------------------------------
case "$FILE_PATH" in
  */.git/*|.git/*) deny "writes into .git/ internals" ;;
esac

# --- Real secrets / credential material -------------------------------------
case "$base" in
  .env|.env.?*)                deny "is a real environment/secrets file" ;;
  id_rsa|id_dsa|id_ecdsa|id_ed25519|*.pem|*.key|*.p12|*.pfx|*.keystore)
                               deny "is private key material" ;;
  .netrc|.npmrc|.pypirc|credentials|.htpasswd)
                               deny "holds credentials" ;;
  secrets|secrets.yml|secrets.yaml|secrets.json|secrets.env|secrets.txt|*.secret|*.secrets)
                               deny "is a secrets file" ;;
esac

# --- Generated lockfiles (regenerate via the package manager, don't hand-edit)
case "$base" in
  package-lock.json|yarn.lock|pnpm-lock.yaml|npm-shrinkwrap.json|\
  uv.lock|poetry.lock|Pipfile.lock|pdm.lock|\
  Cargo.lock|Gemfile.lock|composer.lock|go.sum|flake.lock)
    deny "is a generated lockfile — change it through its package manager" ;;
esac

exit 0
