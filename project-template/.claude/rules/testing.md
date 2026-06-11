---
paths:
  - "tests/**/*.py"
---

# Testing rules (loads only when working under tests/)

- Arrange / Act / Assert structure, separated by blank lines.
- Use fixtures for shared setup; never module-level mutable state.
- Parametrize instead of copy-pasting near-identical tests.
- Every bug fix gets a regression test that fails without the fix.
- Test names describe behavior: `test_parser_rejects_unterminated_block`,
  not `test_parser_2`.
