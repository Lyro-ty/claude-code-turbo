# claude-code-turbo

A complete, opinionated Claude Code configuration that makes every session start fast, stay fast, and finish verified. Built from Anthropic's official best-practices documentation (June 2026) and tuned for a Python + Linux workflow.

## The one principle everything here serves

> Claude's context window fills up fast, and performance degrades as it fills.

Every file in this repo exists to either (a) keep junk out of the context window, (b) make Claude's actions deterministic instead of hopeful, or (c) give Claude a way to verify its own work so you don't have to babysit it.

## What's inside

```
claude-code-turbo/
├── .claude-plugin/             # Plugin packaging: plugin.json + marketplace.json
│   │                           #   (ships home/hooks + home/agents via /plugin install)
├── install.sh                  # User-config half: home/ -> ~/.claude, minus hooks/agents (--verify doctor)
├── new-project.sh              # Project setup: drops 3 small files into any repo
├── home/                       # Your global ~/.claude config (the everywhere kit)
│   ├── CLAUDE.md               # ~25 lines, on purpose
│   ├── settings.json           # Status line + hooks + permission allowlist
│   ├── statusline.sh           # Model | dir | branch | context % | cost
│   ├── hooks/                  # Deterministic guardrails (zero context cost)
│   │   ├── protect-files.sh    #   blocks edits to .env, keys, lockfiles, .git/
│   │   ├── block-dangerous.sh  #   blocks rm -rf system dirs, dd, mkfs, force-push to main, curl|sh
│   │   ├── format.sh           #   formats by language after every edit (ruff/shfmt/prettier/gofmt/rustfmt)
│   │   ├── lib.sh              #   shared audit-log helper (blocked actions -> ~/.claude/logs/hooks.log)
│   │   └── test-gate.sh        #   DORMANT until a project runs /gate
│   ├── rules/                  # python.md, shell.md, typescript.md — load only for matching files
│   ├── skills/                 # /handoff /pr /teach /gate /spec /bootstrap /tune /debug /test — zero cost until typed
│   └── agents/                 # code-reviewer, security-reviewer subagents
├── tests/                      # test-hooks.sh — pins the safety hooks' block/allow behavior (this repo's gate)
├── project-template/           # What new-project.sh copies: 3 files, nothing else
│   ├── CLAUDE.md
│   └── .claude/{settings.json, rules/testing.md}
├── optional/                   # Per-repo add-ons; pull in only when earned
│   ├── github-actions/         #   @claude CI responder
│   ├── REVIEW.md               #   Code Review tuning
│   └── mcp-pairing-skills/     #   MCP + conventions skill pattern
├── scripts/                    # Standalone tools (setup-power.sh, fanout.sh)
├── docs/                       # WORKFLOW.md, POWER.md, CHEATSHEET.md
└── CHANGELOG.md                # Versioned history (VERSION holds the current number)
```

## Install

The kit installs in **two halves**, because Claude Code distributes config two
different ways and each piece belongs in its natural home:

```bash
git clone https://github.com/<you>/claude-code-turbo.git
cd claude-code-turbo

# 1. User config — CLAUDE.md, settings (status line + permissions), rules, skills
./install.sh            # backs up anything it would overwrite
./install.sh --dry-run  # see what it would do first

# 2. Hooks + review subagents — shipped as a plugin (versioned, /plugin update-able).
#    Run these inside a `claude` session:
/plugin marketplace add /absolute/path/to/claude-code-turbo
/plugin install claude-code-turbo@claude-code-turbo

./install.sh --verify   # doctor: validates BOTH halves + runs the hook tests
```

**Why split?** A plugin can ship hooks and subagents but *cannot* ship a status
line, a permissions allowlist, or path-scoped rules — those are user-settings
only ([docs](https://code.claude.com/docs/en/plugins-reference)). So `install.sh`
owns the user-config half; the plugin owns the hooks + agents half. Keeping hooks
out of `settings.json` also means they can't fire twice if you have both.

**Two machines, one config** (Mac + Linux): use link mode on both —

```bash
./install.sh --link
```

Every file in `~/.claude/` becomes a symlink into this repo, so an edit on
either machine (by you *or* by Claude — "add this to CLAUDE.md") shows up in
`git status` immediately. Syncing is just commit on one machine, `git pull` on
the other. Rerun `./install.sh --link` after a pull only when new files were
added; existing links pick up content changes automatically.

One deliberate exception: `settings.json` is always **copied**, never linked,
because Claude Code rewrites it itself (plugin installs, `/statusline`) and an
atomic rewrite would silently replace the symlink with a plain file. When you
change `home/settings.json` in the repo, rerun `./install.sh --link` to push
the copy out. Also note what symlinks don't sync: plugins, language-server
binaries, and auto memory are per-machine — run `scripts/setup-power.sh` on
each box.

macOS: `brew install jq` first (hooks and the status line parse JSON with it).
The gate uses `timeout` when available (`brew install coreutils`) and runs
untimed without it. Notifications use osascript automatically — if none appear,
allow them once: System Settings → Notifications → Script Editor.

**Verify it worked** — automated: `./install.sh --verify` (checks jq, that
settings.json parses, hooks are executable, the status line runs, and the hook
test suite passes). Then in a new `claude` session:
- Type `/` — `handoff`, `pr`, `gate`, `spec`, `bootstrap`, `teach`, `tune`, `debug`, `test` appear in the autocomplete
- `/hooks` — PreToolUse, PostToolUse, Stop, SessionStart, Notification, PermissionRequest all show entries (these come from the plugin — empty here means the plugin isn't installed yet)
- `/plugin` — `claude-code-turbo` is listed as installed
- `/memory` — the user CLAUDE.md is listed
- The status line shows at the bottom with a context gauge

**New machine** = `install.sh` + the two `/plugin` commands. **New project** = one command, then pick a lane:

```bash
./new-project.sh /path/to/your/repo
cd /path/to/your/repo && claude
```

| Starting from | Then run | What you get |
|---|---|---|
| Existing codebase | `/init` | CLAUDE.md tailored from the real code; `/gate` once you trust the tests |
| Empty directory | `/bootstrap` | uv + src layout + ruff/pytest configured + first test green + **gate already armed** |
| Big greenfield build | `/bootstrap` then `/spec` | All of the above, plus an interview-driven SPEC.md a clean session implements |

That's the whole spin-up. Everything in `optional/` and `scripts/` stays out of
your way until a specific project earns it.

## Why each piece exists (the Feynman version)

**CLAUDE.md is short on purpose.** It loads into context at the start of *every* session, every request. The official guidance: target under 200 lines, and for each line ask "would removing this cause Claude to make mistakes?" Bloated CLAUDE.md files cause Claude to ignore your actual instructions. Reference material belongs in skills (loaded on demand) or path-scoped rules (loaded only when matching files are touched).

**Hooks are deterministic; CLAUDE.md is advisory.** An instruction like "never edit .env" is a suggestion the model might forget at 80% context. A `PreToolUse` hook that exits with code 2 is a wall. Anything that must happen *every time with zero exceptions* — formatting, protecting files, blocking dangerous commands — lives in a hook.

**Rules with `paths:` frontmatter are free until needed.** `rules/python.md` only enters context when Claude reads or edits a `.py` file. That's context you get back on every non-Python task.

**Skills with `disable-model-invocation: true` cost zero context.** They're invisible to Claude until you type `/handoff`, `/pr`, or `/teach`. Workflows with side effects should be human-triggered anyway.

**Subagents protect your main context.** The code-reviewer and security-reviewer agents read all the files they want in their *own* context window and send back only a summary. Your main session stays clean for implementation. A fresh context also makes a better reviewer — it isn't biased toward code it just wrote.

**The status line is your fuel gauge.** Context usage is the resource that decides whether a session goes well. The status line shows it on every turn, color-coded, so you `/clear` or `/compact` *before* quality degrades instead of after.

**The permission allowlist kills approval fatigue.** Read-only and known-safe commands (`git status`, `pytest`, `ruff`, `rg`) are pre-approved. Risky ones still prompt. You stop rubber-stamping and start actually reviewing the prompts that matter.

## The daily loop (short version)

1. `claude` → status line confirms a clean context
2. **Explore** in plan mode (Shift+Tab twice): "read src/parser/ and understand how config blocks are tokenized"
3. **Plan**: "I want to add VLAN stanza support. What files change? Create a plan." (Ctrl+G to edit the plan directly)
4. **Implement** out of plan mode, with verification baked into the prompt: "implement the plan. run `pytest tests/parser/` and iterate until green"
5. **Review**: "use the code-reviewer subagent to review the diff against the plan"
6. `/pr` → verified commit and PR
7. `/clear` before the next unrelated task. Always.

Full version with parallel sessions, fan-out, and headless automation: [docs/WORKFLOW.md](docs/WORKFLOW.md).

## Going power-user (tier 2)

Once the daily loop feels natural, [docs/POWER.md](docs/POWER.md) layers on what the heaviest users run:

1. **The verification gate** — `/gate` makes passing tests a *precondition* for Claude ending its turn (Stop hook, with safety valves). The single biggest upgrade.
2. **Code intelligence** — `scripts/setup-power.sh` + the `pyright-lsp` plugin: Claude sees its own type errors after every edit and fixes them in the same turn.
3. **MCP + skill pairing** — official plugins (github, atlassian, sentry) for the connection, a conventions skill for the knowledge. Template included.
4. **CI** — `@claude` on issues/PRs via GitHub Actions, plus a tuned `REVIEW.md` for automatic PR review.
5. **Fleets** — agent view dispatch, Writer/Reviewer pairs, `scripts/fanout.sh`, agent teams.

## Sources (all official, all current)

- Best practices: https://code.claude.com/docs/en/best-practices
- Memory & CLAUDE.md & rules: https://code.claude.com/docs/en/memory
- Hooks guide: https://code.claude.com/docs/en/hooks-guide
- Feature context costs: https://code.claude.com/docs/en/features-overview
- Status line: https://code.claude.com/docs/en/statusline
- Subagents: https://code.claude.com/docs/en/sub-agents
- Skills: https://code.claude.com/docs/en/skills
- Full docs map: https://code.claude.com/docs/en/claude_code_docs_map.md

## License

MIT — take it, fork it, make it yours.
