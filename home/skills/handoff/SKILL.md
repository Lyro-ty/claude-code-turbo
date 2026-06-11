---
name: handoff
description: Write a HANDOFF.md capturing session state so a fresh session (or a teammate) can resume without re-explaining anything
disable-model-invocation: true
---

Write a `HANDOFF.md` in the project root capturing the current state of this session so a fresh session can pick up exactly where we left off. A fresh session with a good handoff beats a long session with polluted context.

Include, in this order:

1. **Goal** — what we're building/fixing, in one sentence.
2. **Status** — what's done, what's in progress, what hasn't started.
3. **Files touched** — list every file modified this session with a one-line reason each. Use `git status --porcelain` and `git diff --stat` to be exact.
4. **Verification** — the exact command(s) that prove the work is correct (e.g. `pytest tests/parser/ -x`), and their current pass/fail state.
5. **Decisions made** — non-obvious choices and the one-line *why* for each.
6. **Known issues / next steps** — ordered list, most important first.
7. **Gotchas** — anything that wasted time this session (env quirks, misleading errors, flaky tests).

Keep it under 80 lines. Be specific: file paths, command output, error messages. No filler.

After writing it, tell me: "Handoff written. Start the next session with: `read HANDOFF.md and continue from the next steps`."
