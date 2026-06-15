---
paths:
  - "**/*.ts"
  - "**/*.tsx"
---

# TypeScript rules (loads only when working with .ts/.tsx files)

- Strict mode assumed. No `any` — use `unknown` plus narrowing, or a real type.
- `type` aliases + discriminated unions for data shapes; `interface` for
  extensible object contracts. Don't mix the two arbitrarily.
- No non-null assertions (`!`) to silence the compiler — handle the null case.
- Async: `await` inside `try/catch`; never leave a floating promise. Prefer
  `Promise.all` over awaiting in a loop when the calls are independent.
- Prettier owns formatting (runs via the format hook) — don't hand-align or
  argue with it.
- Tests: use whatever the repo already uses (vitest/jest); one behavior per
  test; name by behavior, not number.
