---
paths:
  - "**/*.py"
---

# Python rules (loads only when working with .py files)

- Target Python 3.11+. Use modern syntax: `match`, `X | None` unions, `pathlib`.
- Type hints on all public functions and dataclass/Pydantic models for structured data.
- Tests: pytest, one behavior per test, name as `test_<unit>_<scenario>_<expected>`.
  Prefer real objects over mocks; mock only at process/network boundaries.
- Errors: raise specific exceptions; never bare `except:`; never swallow
  exceptions silently. Include the failing value in the message.
- Use `logging` (module-level logger), never `print`, in library code.
- After edits, ruff runs automatically via hook — don't spend turns formatting manually.
