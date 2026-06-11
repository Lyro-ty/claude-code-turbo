# Code review guidance

<!-- Read by GitHub Code Review (https://code.claude.com/docs/en/code-review)
     and by the code-reviewer subagent. Keep it focused: a long REVIEW.md
     dilutes the findings that matter. -->

## Report
- Bugs and logic errors with concrete failure scenarios
- Unhandled edge cases: empty input, malformed input, partial failure
- Behavior changes without a matching test in the same PR
- Secrets, credentials, or tokens anywhere in the diff
- subprocess/shell usage with unsanitized input

## Do not report
- Style and formatting (ruff owns that)
- Hypothetical future requirements
- Suggestions to add abstraction layers "for flexibility"

## Project-specific
<!-- Add the 2-3 invariants reviewers must always check, e.g.:
- Parser changes must keep the translation report structurally valid
- Version-gated features must be behind a feature flag, never a version string compare
-->
