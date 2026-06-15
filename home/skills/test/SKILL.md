---
name: test
description: Write meaningful tests for code that lacks them - behavior and edge cases, not coverage theater
disable-model-invocation: true
---

Write tests for: $ARGUMENTS (if empty, ask which module/function — or infer
from the most recent change and confirm with me).

Goal: tests that would CATCH a real regression, not tests that just execute
lines for a coverage number.

1. **Enumerate behaviors.** Read the target and list its behaviors: the happy
   path(s), each branch, and the boundaries (empty, None/null, zero, max,
   malformed, duplicate, concurrent). Show me this list before writing.
2. **Use the repo's existing framework** (pytest/vitest/jest/go test...). Match
   its conventions and file layout. Don't introduce a new test dependency.
3. **One behavior per test**, named by behavior
   (`test_parser_rejects_unterminated_block`, not `test_parser_2`).
   Arrange/Act/Assert separated by blank lines. Parametrize instead of
   copy-pasting near-identical cases.
4. **Prefer real objects.** Mock only at process/network/clock boundaries — a
   test full of mocks usually just tests the mocks.
5. **Assert on behavior and values**, not on internal call counts, unless the
   interaction itself is the contract.
6. **Prove they bite.** Run the suite (green), then briefly break the code under
   test to confirm a test fails, and restore it. Show me a test actually
   catching the breakage.
7. **Report** what's covered and, honestly, what isn't worth testing here and
   why.

No assert-True filler, no coverage-only tests.
