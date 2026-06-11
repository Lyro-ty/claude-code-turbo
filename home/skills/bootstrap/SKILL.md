---
name: bootstrap
description: Turn an empty directory into a verified, gated Python project skeleton - uv, src layout, ruff+pytest configured, first test green, gate armed
disable-model-invocation: true
---

Bootstrap this directory as a Python project. Name/purpose: $ARGUMENTS (if
empty, infer from the directory name and confirm with me in one question).

Do these in order, showing output for the verification steps:

1. **Git**: `git init` if not already a repo. Write a Python .gitignore
   (.venv/, __pycache__/, dist/, .pytest_cache/, .ruff_cache/, *.egg-info/).
2. **Project**: `uv init` style layout — pyproject.toml with the project
   metadata, `src/<package>/__init__.py`, and dev deps `pytest` + `ruff`.
   Configure in pyproject.toml: ruff (line-length 100, target py311+) and
   pytest (`testpaths = ["tests"]`).
3. **First real test**: create `tests/test_smoke.py` that imports the package
   and asserts something true about it (version string exists, package
   imports). Not `assert True` — the test must exercise the import path.
4. **Prove it**: run `uv run pytest -q` and `uv run ruff check .`. Both must
   pass. Show me the output.
5. **Arm the gate**: write `uv run pytest -x -q` to `.claude/gate.cmd` —
   from this moment I can't end a turn with red tests. Confirm it's armed.
6. **Tailor CLAUDE.md**: update the Commands section to match what actually
   exists now (exact test/lint/run commands). Delete template placeholders
   that don't apply yet.
7. **First commit**: `chore: bootstrap project skeleton` — and stop there;
   don't push anywhere without asking.

Then tell me: "Bootstrapped and gated. If this is a real build, run /spec
next to design it before writing feature code."
