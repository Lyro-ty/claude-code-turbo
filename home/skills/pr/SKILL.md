---
name: pr
description: Run the full verified-commit-and-PR workflow - tests, lint, conventional commit, push, gh pr create
disable-model-invocation: true
---

Ship the current work as a verified commit and pull request. Optional argument: $ARGUMENTS (extra context for the PR description).

Follow these steps in order. **Stop and report if any step fails** — never skip a failing check to keep going.

1. **Review the diff**: run `git status` and `git diff` (plus `git diff --staged`). Summarize what changed in 2-3 bullets. If anything unrelated to the current task is in the diff, ask me whether to include it.
2. **Verify**: run the project's test command (check CLAUDE.md, then `pyproject.toml`/`Makefile`/`package.json` for it). Show the output. If tests fail, fix the root cause first.
3. **Lint**: run `ruff check .` (or the project's linter). Fix findings.
4. **Branch check**: if on `main`/`master`, create a branch named `<type>/<short-kebab-description>` (e.g. `feat/vlan-stanza-parser`).
5. **Commit**: conventional commit format — `type(scope): summary` under 72 chars, body explaining *why* (not what). Types: feat, fix, docs, refactor, test, chore.
6. **Push and open PR**: `git push -u origin <branch>`, then `gh pr create` with:
   - Title matching the commit summary
   - Body: **What** (2-3 bullets), **Why** (1-2 sentences), **Verification** (the exact test command and its result)
7. **Report**: paste the PR URL.
