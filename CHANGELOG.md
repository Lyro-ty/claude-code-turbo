# Changelog

All notable changes to claude-code-turbo are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/); versions aim for
[Semantic Versioning](https://semver.org/).

## [0.2.0] — 2026-06-11

The "apply the toolkit's own philosophy to itself" release: the safety hooks are
now tested, the formatting is multi-language, and the install can self-check.

### Added
- **Plugin packaging** (`.claude-plugin/plugin.json` + `marketplace.json`,
  `home/hooks/hooks.json`): the hooks and review subagents now ship as an
  installable, versioned plugin (`/plugin install claude-code-turbo@claude-code-turbo`),
  with bundled scripts resolved via `${CLAUDE_PLUGIN_ROOT}`. The status line,
  permissions allowlist, rules, and skills can't live in a plugin, so they stay
  with `install.sh` — a deliberate two-half split (no double-wired hooks).
- **Hook test suite** (`tests/test-hooks.sh`): 69 zero-dependency, table-driven
  cases pinning every block/allow decision of the safety hooks — including the
  things they deliberately *don't* block. Wired as this repo's own verification
  gate (`.claude/gate.cmd`).
- **Multi-language formatting** (`home/hooks/format.sh`): dispatches by file
  extension across ruff, shfmt, prettier, gofmt, and rustfmt, each guarded by
  `command -v` so a missing tool is a no-op. Replaces the Python-only hook.
- **Language rule packs**: path-scoped `home/rules/shell.md` and
  `home/rules/typescript.md` (free until a matching file is touched).
- **Hook audit log** (`home/hooks/lib.sh`): append-only record of blocked
  actions at `~/.claude/logs/hooks.log`, so false positives are visible and
  tunable. Redirect with `CLAUDE_HOOK_LOG=/path`, disable with `CLAUDE_HOOK_LOG=0`.
- **`install.sh --verify`** doctor mode: validates jq, that `settings.json`
  parses, that hooks are executable, that the status line runs on real input,
  and runs the hook test suite. Exits non-zero on any failure.
- **New skills**: `/debug` (reproduce → isolate → root-cause → regression test)
  and `/test` (meaningful tests, not coverage theater).
- **`.editorconfig`** so formatters match this repo's own style instead of
  fighting it.

### Changed
- `home/hooks/block-dangerous.sh` now also blocks: recursive deletes of system
  and macOS directories (`/etc`, `/usr`, `/System`, ...), `dd` to block devices,
  `mkfs`, fork bombs, `find -delete` / `-exec rm`, `git clean -fdx`, and
  sudo-prefixed deletes. Documents that `rm -rf` of a relative path or home
  *subpath* stays allowed by design (indistinguishable from legitimate cleanup).
- `home/hooks/protect-files.sh` now matches on basename and globs with an
  explicit template allowlist, fixing false positives (`.env.example`, any path
  containing the word "secrets") and covering more lockfiles and key types.
- `home/settings.json` no longer declares hooks (the plugin owns them) — it now
  carries only the status line and permissions allowlist. The PostToolUse
  formatter, now in the plugin's `hooks.json`, points at `format.sh`.
- `install.sh` installs the user-config half only (skips `hooks/` and `agents/`,
  which ship via the plugin) and prints the `/plugin` follow-up commands.

### Removed
- `home/hooks/format-python.sh` — superseded by `home/hooks/format.sh`.

## [0.1.0]

Initial public configuration: short CLAUDE.md, settings with status line + hooks
+ permission allowlist, deterministic guardrail hooks, path-scoped Python rules,
the `/handoff /pr /teach /gate /spec /bootstrap /tune` skills, code-reviewer and
security-reviewer subagents, the project template, the optional add-ons, the
power-user scripts, and the WORKFLOW / POWER / CHEATSHEET docs.
