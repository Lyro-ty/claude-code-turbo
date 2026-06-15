# Cheatsheet

## Keys
| Key | Action |
|---|---|
| `Shift+Tab` | Cycle permission modes (default → acceptEdits → plan) |
| `Esc` | Stop Claude mid-action (context preserved) |
| `Esc Esc` | Rewind menu (restore conversation/code/both, or summarize) |
| `Ctrl+G` | Open the current plan in your editor |

## Commands (in-session)
| Command | What it does |
|---|---|
| `/init` | Generate/refine project CLAUDE.md from the codebase |
| `/clear` | Reset context — use between unrelated tasks |
| `/compact <focus>` | Compact context, preserving what you name |
| `/btw <question>` | Side question that never enters context |
| `/rewind` | Checkpoint menu |
| `/rename <name>` | Name the session for later resume |
| `/memory` | List loaded CLAUDE.md/rules files; toggle auto memory |
| `/hooks` | Browse configured hooks (read-only) |
| `/permissions` | Manage allow/deny rules |
| `/mcp` | MCP server status + per-server token cost |
| `/statusline <desc>` | (Re)generate the status line script |
| `/agents` | Manage subagents |
| `/plugin` | Browse plugin marketplace |
| `/goal <condition>` | Keep working until an evaluator says the condition holds |
| `/loop` | Run a prompt on a schedule |

## This repo's custom skills
| Command | What it does |
|---|---|
| `/handoff` | Write HANDOFF.md so a fresh session can resume cold |
| `/pr` | Verified pipeline: diff → tests → lint → branch → commit → gh pr |
| `/teach [topic]` | Feynman explanation of the last change |
| `/gate [on\|off\|cmd]` | Toggle the hard verification gate for this project |
| `/bootstrap [name]` | Empty dir → verified, gated Python skeleton |
| `/spec [idea]` | Interview → self-contained SPEC.md for a clean session |
| `/debug [symptom]` | Reproduce → isolate → root-cause → regression test (no guess-patching) |
| `/test [target]` | Write tests that catch regressions, not coverage theater |
| `/tune` | Monthly config health check — deletes more than it adds |

## Subagents installed
```
use the code-reviewer subagent to review the diff against the plan
use the security-reviewer subagent on this diff
use subagents to investigate <question>     # built-in Explore, keeps main context clean
```

## Review: which tool when
| Tool | What it is | Reach for it when |
|---|---|---|
| `code-reviewer` subagent | Local, fresh-context review of the working diff | Mid-flow, before `/pr` — fast, free, in your terminal |
| `/code-review [low\|high]` | Bundled one-shot review skill | A quick pass without spelling out the subagent invocation |
| `/code-review ultra` | Multi-agent cloud review of the branch/PR (billed, user-triggered) | Final, thorough sweep before merge on something high-stakes |

## CLI
| Command | What it does |
|---|---|
| `claude` | Interactive session |
| `claude --continue` | Resume most recent session |
| `claude --resume` | Pick a session to resume |
| `claude -p "prompt"` | Headless one-shot |
| `claude -p "..." --output-format json` | Structured output for scripts |
| `claude -p "..." --allowedTools "Edit,Bash(pytest*)"` | Scoped unattended run |
| `claude --permission-mode auto -p "..."` | Classifier-supervised autonomy |
| `cat error.log \| claude -p "explain"` | Pipe data in |
| `claude --worktree` | Start in an isolated git worktree |
| `claude agents` | Agent view: monitor/dispatch background sessions |
| `./scripts/fanout.sh list.txt "prompt {}"` | Parallel headless runs with scoped tools |

## Decision table: where does an instruction live?
| It is... | Put it in |
|---|---|
| Needed every session ("use uv, not pip") | CLAUDE.md |
| Only relevant to some files ("pytest conventions") | `.claude/rules/*.md` with `paths:` |
| Reference material or an invocable workflow | Skill (`.claude/skills/<name>/SKILL.md`) |
| Must happen every time, no exceptions | Hook |
| A task that reads lots of files | Subagent |
| Connecting to an external service | MCP server |
| All of the above, shared across repos | Plugin |

## Power setup (one-time)
```
./scripts/setup-power.sh                                # pyright binary + guide
/plugin install pyright-lsp@claude-plugins-official     # in-session
/plugin install github@claude-plugins-official
/install-github-app                                     # per repo, enables @claude CI
/gate                                                   # per repo, hard test gate
```

## Red flags (from the official failure patterns)
- Mixing unrelated tasks in one session → `/clear`
- Correcting the same mistake a third time → `/clear` + better prompt
- CLAUDE.md over ~200 lines → prune or convert to rules/skills/hooks
- Shipping anything you couldn't verify → add a check first
- "Investigate X" with no scope → narrow it or use a subagent
