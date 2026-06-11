---
name: spec
description: Interview me about something I want to build, then write a self-contained SPEC.md a fresh session can implement
disable-model-invocation: true
---

I want to build: $ARGUMENTS (if empty, ask me what we're building first).

Interview me in detail using the AskUserQuestion tool. Ask about technical
implementation, interfaces/UX, data shapes, edge cases, failure modes, and
tradeoffs. Don't ask obvious questions — dig into the hard parts I might not
have considered. One question-set at a time; keep interviewing until we've
covered everything material.

Then write SPEC.md, self-contained enough that a session with NO memory of
this conversation can implement it:

1. **Goal** — one paragraph, plain language.
2. **Scope** — what's in. **Out of scope** — explicitly what's not (this is
   what keeps implementation sessions from wandering).
3. **Design** — the files/modules to create, their interfaces, and data shapes.
   Name actual paths and function signatures where decided.
4. **Decisions** — each choice we made in the interview and the one-line why,
   so the implementer doesn't relitigate them.
5. **Verification** — ordered, concrete: the test cases to write first, and an
   end-to-end check that proves the feature works.
6. **Milestones** — 2-5 chunks, each independently verifiable.

Finish by telling me: "Spec written. Now run `/clear`, then:
`read SPEC.md and implement milestone 1. Write the tests first.`
Clean context implements better than this conversation will."
