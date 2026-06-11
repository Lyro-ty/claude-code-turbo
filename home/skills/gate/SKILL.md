---
name: gate
description: Enable or disable the hard verification gate for this project (Stop hook that blocks the turn until tests pass)
disable-model-invocation: true
---

Manage this project's verification gate. Argument: $ARGUMENTS ("on", "off", or a custom command).

The gate is a Stop hook (~/.claude/hooks/test-gate.sh) that re-runs the command
in `.claude/gate.cmd` every time you try to end a turn, and blocks until it
passes (max 3 fix attempts per session, then it yields).

If $ARGUMENTS is "off": delete `.claude/gate.cmd` and confirm the gate is disabled.

If $ARGUMENTS is "on" or empty:
1. Find this project's fastest reliable verification command — check CLAUDE.md,
   pyproject.toml, Makefile, package.json. Prefer something under ~60 seconds
   (e.g. `uv run pytest -x -q`); the gate runs on EVERY turn end, so a slow
   command makes the whole session sluggish.
2. Run it once right now to prove it passes from a clean state. If it fails,
   tell me — never gate on a command that's already red.
3. Write the single-line command to `.claude/gate.cmd`.
4. Confirm: "Gate enabled: `<command>`. I can no longer end a turn while this fails."

If $ARGUMENTS is anything else, treat it as the gate command itself: verify it
runs and passes, then write it to `.claude/gate.cmd`.
