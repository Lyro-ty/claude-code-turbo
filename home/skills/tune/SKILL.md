---
name: tune
description: Monthly config health check - audit CLAUDE.md against reality, time the gate, find rules/skills worth extracting, prune stale files
disable-model-invocation: true
---

Run a maintenance pass on this project's Claude Code setup. The goal is to
make the config SMALLER and TRUER, not bigger. Report findings before
changing anything; make edits only after I approve.

1. **CLAUDE.md vs reality**
   - Run every command listed in CLAUDE.md's Commands section. Flag any that
     fail or differ from what pyproject.toml/Makefile actually define.
   - Flag instructions Claude now follows by default (candidates to DELETE —
     if behavior is right without the line, the line is noise).
   - Flag anything over ~200 lines total across CLAUDE.md + rules, and
     propose what moves to a path-scoped rule or an on-demand skill.

2. **Gate timing**
   - If .claude/gate.cmd exists, time it: `time bash .claude/gate.cmd`.
   - Over ~30s: propose a faster subset for the gate (e.g. unit tests only,
     `-m "not slow"`) and confirm the full suite still runs in /pr and CI.

3. **Promotion candidates**
   - Search recent history for repetition: `git log --oneline -30`, plus my
     description of anything I keep re-explaining. Repeated correction →
     propose a one-line rule. Repeated multi-step workflow → propose a skill.
     Repeated investigation pattern → propose a subagent.

4. **Stale artifacts**
   - List HANDOFF.md / SPEC.md files whose content is now done or obsolete
     (cross-check against git log). Propose deleting or archiving them.

5. **Auto memory audit**
   - Remind me to skim /memory's auto-memory folder for anything wrong or
     outdated that Claude saved on its own.

Output: a short report — KEEP / DELETE / PROMOTE / FIX lists — then ask which
to apply. A healthy tune deletes more lines than it adds.
