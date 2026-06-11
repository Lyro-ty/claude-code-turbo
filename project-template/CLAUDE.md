# <Project Name>

> Run /init in a Claude Code session to refine this from the real codebase,
> then ruthlessly prune. For every line ask: "would removing this cause
> Claude to make mistakes?" If not, delete it.

## Commands
- Setup: `uv sync`
- Test (fast, use while iterating): `uv run pytest tests/<area>/ -x -q`
- Test (full, before commit): `uv run pytest`
- Lint: `uv run ruff check .`
- Run: `uv run python -m <package>`

## Architecture
<!-- 3-6 bullets max. Where things live and the one or two decisions Claude
     can't infer by reading code. Link to docs instead of explaining here. -->
- Entry point: `src/<package>/__main__.py`
- <module>: <one-line responsibility>

## Workflow
- Branch from main: `feat/<desc>`, `fix/<desc>`. Never commit directly to main.
- Every behavior change needs a test in the same PR.
- Verification before claiming done: run the full test suite and show output.

## Gotchas
<!-- Only non-obvious traps that have actually bitten someone. -->
