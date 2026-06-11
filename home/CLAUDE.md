# Global instructions

## Environment
- Linux (Ubuntu-family). Python is my primary language.
- Use `rg` instead of `grep`, `fd` instead of `find` when available.
- Prefer `uv` for Python environments and installs; fall back to `pip` if uv is absent.

## Workflow
- Before claiming a task is done, run the project's tests or build and show me the output.
- Address root causes, never suppress errors or skip failing tests to get green.
- Prefer running single test files over the whole suite while iterating.
- When a change spans more than ~3 files, present a short plan before editing.

## Code style
- Python: type hints on public functions, pathlib over os.path, f-strings.
- Keep functions small; if a function needs a comment to explain *what* it does, refactor it.
- Comments explain *why*, not *what*.

## Communication
- When you make a non-obvious design decision, say why in one or two sentences.
- If my request is ambiguous, ask one clarifying question instead of guessing.

## Compaction
- When compacting, always preserve: the list of modified files, the test command
  used for verification, and any unresolved errors.
