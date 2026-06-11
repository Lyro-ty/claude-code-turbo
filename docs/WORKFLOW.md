# The Turbocharged Workflow

Everything here follows from one fact: **the context window is your fuel tank.** Every message, every file Claude reads, every command output burns fuel, and model quality degrades as the tank empties. The whole workflow is fuel management plus one other idea — *give Claude a check it can run, so the verification loop closes without you.*

---

## 0. Session startup (automatic — that's what this repo installed)

When you type `claude`, you get for free:

| What loads | Cost | Why it's shaped this way |
|---|---|---|
| `~/.claude/CLAUDE.md` + project `CLAUDE.md` | Every request | Kept under ~200 lines total so instructions don't get lost in noise |
| `rules/python.md` | Only when a `.py` file is touched | Path-scoped rules are free until needed |
| Skill *descriptions* (`/handoff`, `/pr`, `/teach`) | Zero | `disable-model-invocation: true` hides them until you invoke them |
| Hooks | Zero | Run as external scripts outside the model entirely |
| Status line | Zero (local) | Your fuel gauge: context %, branch, cost |

Verify once after installing: `/hooks` (six hook groups listed), `/memory` (CLAUDE.md files listed), and the status line at the bottom.

---

## 1. The core loop: Explore → Plan → Implement → Review → Commit

### Explore (plan mode)
Press **Shift+Tab** twice to enter plan mode — Claude reads and answers but can't change anything. Point it at sources, don't make it wander:

```
read src/parser/ and understand how config blocks are tokenized.
also look at how feature flags gate version differences.
```

Skip this entirely for one-sentence-diff changes (typo, log line, rename). Plan mode earns its overhead when the change spans files or you're unsure of the approach.

### Plan
Still in plan mode:

```
I want to add VLAN stanza support to the parser. What files change?
What are the edge cases? Create a plan.
```

Press **Ctrl+G** to open the plan in your editor and fix it directly before approving. The `PermissionRequest` hook in this repo auto-approves the exit-plan-mode prompt, so accepting the plan flows straight into implementation.

### Implement — with verification in the prompt
This is the single highest-leverage habit. Compare:

> ❌ "implement the VLAN parser"
>
> ✅ "implement the VLAN parser from your plan. Write tests first covering: empty stanza, nested stanza, unterminated block. Run `uv run pytest tests/parser/ -x` and iterate until green. Show me the final test output."

The check (test command + expected result) turns a session you babysit into a session that finishes itself. For long unattended runs, escalate the check: set it as a `/goal` condition, or as a Stop hook that blocks the turn from ending until the suite passes.

### Review (fresh context, on purpose)
```
use the code-reviewer subagent to review the diff against the plan
```

The reviewer runs in its own context window — it isn't biased toward code it just wrote, and the dozens of files it reads don't burn *your* fuel. For anything touching input parsing, subprocess, auth, or the network:

```
use the security-reviewer subagent on this diff
```

One caution from the official docs: a reviewer asked to find gaps will usually find *some*. Only chase findings that affect correctness or stated requirements; treat the rest as optional.

### Commit
```
/pr
```
Runs the bundled skill: diff review → full test suite → lint → branch → conventional commit → `gh pr create` with a Verification section. It stops on any failure instead of papering over it.

---

## 2. Context hygiene (the part everyone skips)

- **`/clear` between unrelated tasks. Every time.** The "kitchen sink session" — task A, side question, back to task A — is the #1 documented failure pattern.
- **Two failed corrections = clear and restart.** If you've corrected Claude twice on the same thing, the context is polluted with failed approaches. `/clear`, then write a better first prompt incorporating what you learned. A clean session with a better prompt beats a long session with accumulated corrections.
- **`/btw` for side questions.** The answer appears in an overlay and never enters history. Free curiosity.
- **Watch the gauge.** Green (<50%): cruise. Yellow: wrap up the current unit of work. Red (≥75%): `/handoff`, then `/clear` and resume from HANDOFF.md — or `/compact Focus on <the thing that matters>`.
- **Compaction is lossy.** The `SessionStart(compact)` hook in this repo re-injects `git status` + recent log automatically, and CLAUDE.md tells Claude what to preserve. Still, prefer handoff-and-clear over repeated compaction for long projects.
- **Scope investigations or delegate them.** "Investigate X" with no bounds reads hundreds of files into your context. Either narrow it ("look only at src/auth/") or push it down: `use subagents to investigate how token refresh works and report back`.

---

## 3. Session management

- **Name your sessions**: `/rename oauth-migration`. Resume with `claude --resume` (picker) or `claude --continue` (most recent). Each workstream keeps its own persistent context, like branches.
- **Checkpoints**: every prompt creates one. **Esc** stops Claude mid-action; **Esc Esc** / `/rewind` restores conversation, code, or both. This makes "try the risky approach" cheap — if it fails, rewind. (Checkpoints only track Claude's changes; they're not a git replacement.)
- **`/handoff` at the end of any session you'll resume tomorrow** — future-you starts with `read HANDOFF.md and continue` instead of ten minutes of re-explaining.

---

## 4. Scaling past one session

**Parallel worktrees** — two features at once without edit collisions:
```bash
git worktree add ../proj-feature-b -b feature-b
cd ../proj-feature-b && claude
```

**Writer/Reviewer split** — session A implements; session B (fresh context) reviews the file; feed B's findings back to A.

**Headless / fan-out** — Claude as a Unix tool:
```bash
# One-off
claude -p "explain what this stack trace means" < error.log

# Structured output for scripts
claude -p "list all CLI entry points in this repo" --output-format json

# Migration fan-out: generate file list, then loop
for f in $(cat files.txt); do
  claude -p "Convert $f from argparse to click. Run its tests. Print OK or FAIL." \
    --allowedTools "Edit,Bash(uv run pytest*)"
done
```
Test the prompt on 2-3 files, refine, then run the full set. `--allowedTools` is your blast radius control for unattended runs.

**Auto mode** for low-supervision sessions: `claude --permission-mode auto -p "fix all ruff errors"` — a classifier reviews each command and blocks only what looks risky.

---

## 5. Maintaining the config itself

The setup compounds if you maintain it like code:

- Claude corrects the same mistake twice → add one line to CLAUDE.md.
- A rule keeps being ignored → the file is too long; prune, or convert the rule to a hook (advisory → deterministic).
- A workflow you've typed three times → make it a skill.
- An investigation pattern you repeat → make it a subagent.
- Claude already does something right without the instruction → delete the instruction.

Ask Claude to do this maintenance for you: *"add a rule to CLAUDE.md that we use click, not argparse"* or *"write a hook that blocks edits to the migrations folder."*

---

## Sources
- https://code.claude.com/docs/en/best-practices
- https://code.claude.com/docs/en/memory
- https://code.claude.com/docs/en/hooks-guide
- https://code.claude.com/docs/en/features-overview
- https://code.claude.com/docs/en/sub-agents
- https://code.claude.com/docs/en/headless
