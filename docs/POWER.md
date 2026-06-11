# Power Operations

Tier 2: what separates a well-configured Claude Code setup from how the heaviest users actually run it. Four upgrades, in order of payoff.

---

## 1. The verification gate (hard enforcement)

**The idea**: stop *asking* Claude to run tests, make passing tests a precondition for ending the turn.

This repo ships a global `Stop` hook (`hooks/test-gate.sh`) that is dormant until a project opts in by having a `.claude/gate.cmd` file. When present, every time Claude tries to finish, the hook runs that command. Fail → the turn is blocked and Claude receives the failing output with instructions to fix the root cause. Pass → the turn ends.

Enable it per project:

```
/gate                      # Claude finds the test command, verifies it passes, writes gate.cmd
/gate uv run pytest -x -q  # or specify it yourself
/gate off                  # disable
```

Design notes that matter (learned the hard way by people before you):

- **The gate must be fast.** It runs on *every* turn end. A 30-second targeted suite is great; a 10-minute integration suite makes the session unusable. Gate on `pytest -x -q tests/unit/`, run the full suite in `/pr` and CI.
- **The gate must be green before you enable it.** Gating on an already-red suite traps the session in fix-the-world mode. `/gate` checks this for you.
- **Safety valves are not optional.** A Stop hook that always blocks never lets Claude stop. Ours yields after 3 failed fix attempts (with a stderr warning to you), and Claude Code itself force-ends after 8 consecutive blocks. Deleting `gate.cmd` disables it instantly.

For goal-shaped conditions rather than a command ("the parser handles all 12 fixture configs"), use `/goal <condition>` instead — a separate evaluator model re-checks it after every turn. Command = gate. Judgment = goal.

---

## 2. Code intelligence (LSP)

One-time setup, permanent quality bump for Python work:

```bash
npm install -g pyright          # or: pip install pyright
# then, inside any Claude Code session:
/plugin install pyright-lsp@claude-plugins-official
/reload-plugins
```

What changes: after **every edit Claude makes**, the language server reports type errors, missing imports, and syntax issues straight back to Claude — it notices and fixes its own mistakes *in the same turn*, before you ever see them. It also gets real go-to-definition, find-references, and call hierarchies instead of grep approximations. On a parser codebase with a typed IR (Pydantic models everywhere), this is the difference between Claude guessing how a node type is used and Claude *knowing*.

Caveat from the docs: pyright can eat memory on very large projects. If a repo gets sluggish, `/plugin disable pyright-lsp` there and rely on built-in search.

`scripts/setup-power.sh` walks through all of this.

---

## 3. MCP + skill pairing (connection + knowledge)

Power users don't just connect MCP servers — they pair each one with a skill that teaches Claude how to use it *well*. The MCP server is the phone line; the skill is knowing who to call and what to say.

```
/plugin install github@claude-plugins-official      # source control MCP
/plugin install atlassian@claude-plugins-official   # Jira/Confluence MCP
/plugin install sentry@claude-plugins-official      # error monitoring MCP
```

Then copy `optional/mcp-pairing-skills/jira-conventions/` and fill in your project keys, field conventions, and query patterns. Without the skill, Claude runs unbounded JQL queries and guesses at issue types. With it, every interaction follows your conventions on the first try. The same pattern applies to any service: database MCP + schema/query-patterns skill, Sentry MCP + project/alert-conventions skill.

Hygiene: MCP tools cost context when used and connections can drop silently. `/mcp` shows per-server token cost and status — disconnect servers you aren't actively using, and check it if Claude suddenly "forgets" a tool exists.

---

## 4. CI: Claude past the terminal

Two pieces, both in `optional/`:

**`@claude` in issues and PRs** (`optional/github-actions/claude.yml`, copied to `.github/workflows/`): comment `@claude fix the TypeError in the parser` on an issue and a bounded action run (`--max-turns 15`) implements it and opens a PR. One-time setup per repo: run `/install-github-app` inside a session in that repo (installs the GitHub app and the `ANTHROPIC_API_KEY` secret), then commit the workflow file.

**Tuned automatic review** (`REVIEW.md`): GitHub Code Review reads this file to know what to flag and — just as important — what *not* to flag. The template tells it to skip style (ruff owns that) and hypothetical-future-needs suggestions, and to focus on bugs, missing tests, and secrets. Add your 2-3 project invariants and keep it short; a long REVIEW.md dilutes the findings that matter.

The full loop this creates: you work in the terminal with the gate on → `/pr` opens a verified PR → Code Review checks it against REVIEW.md → teammates (or you, tomorrow) tag `@claude` for follow-ups → it pushes fixes to the same branch.

---

## 5. Running fleets

**Dispatch background sessions, monitor with agent view**: `claude agents` opens a dashboard of every running session — state, PR status, peek-and-reply, attach. Dispatch work without leaving your current session: *"dispatch a background agent to add fixture coverage for the VLAN stanzas"*. Background sessions get isolated worktrees automatically so edits never collide.

**Writer/Reviewer as a habit, not a trick**: session A implements; session B (fresh context, often in a second worktree) reviews. Fresh context reviews are measurably better because the reviewer isn't attached to the code. The `/code-review` bundled skill does a one-shot version of this in a subagent.

**Fan-out for mechanical changes at scale** (`scripts/fanout.sh`): generate a file list, test the prompt on 2-3 files, then run the batch with scoped permissions and per-file logs:

```bash
claude -p "list every module still using argparse, one path per line" > files.txt
./scripts/fanout.sh files.txt "Migrate {} from argparse to click. Run its tests. Print OK or FAIL."
```

**Agent teams** (experimental, opt-in: `CLAUDE_CODE_ENABLE_AGENT_TEAMS=1`): independent sessions that message each other and share a task list. The documented sweet spots are parallel code review (security/perf/tests reviewers simultaneously) and debugging with competing hypotheses. Token cost is much higher than subagents — each teammate is a full Claude instance — so reach for this only when teammates genuinely need to talk to each other.

**Unattended autonomy**: `claude --permission-mode auto -p "fix all ruff errors"` — a classifier reviews each command, blocking scope escalation and risky actions while routine work proceeds. Combine with the gate and `--max-turns` for bounded, self-verifying runs.

---

## The complete stack, bottom to top

| Layer | Mechanism | Guarantees |
|---|---|---|
| Knowledge | CLAUDE.md, rules, skills | Claude knows your conventions |
| Connection | MCP + pairing skills, LSP plugin | Claude sees your tools and type errors |
| Enforcement | PreToolUse/PostToolUse hooks, gate, `/goal` | Bad actions blocked, work verified before turns end |
| Independence | Subagents, dispatch, fan-out, auto mode | Work happens without your attention |
| Review | code-reviewer subagent, Code Review + REVIEW.md, `@claude` | A fresh context checks everything before merge |

Each layer assumes the ones below it. Don't run unattended fleets (layer 4) without enforcement (layer 3) — that's the documented order of operations, and it's also just CISSP Domain 7 logic: detection and prevention controls before you scale operations.

## Sources
- https://code.claude.com/docs/en/hooks (Stop event, decision control)
- https://code.claude.com/docs/en/discover-plugins (code intelligence, official marketplace)
- https://code.claude.com/docs/en/github-actions
- https://code.claude.com/docs/en/code-review
- https://code.claude.com/docs/en/agent-view
- https://code.claude.com/docs/en/agent-teams
- https://code.claude.com/docs/en/goal
