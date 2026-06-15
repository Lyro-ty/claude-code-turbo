---
name: debug
description: Drive a bug to root cause with the reproduce -> isolate -> minimal-fix -> regression-test loop, instead of guessing at patches
disable-model-invocation: true
---

We're debugging: $ARGUMENTS (if empty, ask me for the symptom and how to
trigger it).

Work the bug methodically. Do NOT propose a fix until you can reproduce it and
explain *why* it happens.

1. **Reproduce first.** Find or write the smallest command or test that triggers
   the failure every time. If you can't reproduce it, say so and tell me what
   you need (input, env, logs) — don't guess at a fix in the dark.
2. **Capture the evidence.** The exact error, stack trace, and the values
   involved. Quote them; don't paraphrase.
3. **Isolate.** Narrow to the smallest code region that produces it. State your
   current hypothesis in one sentence, then run a check designed to *disprove*
   it. Bisect (git bisect, targeted prints, or a binary search over inputs)
   instead of reading everything.
4. **Name the root cause** in one or two sentences: why the code produces the
   wrong result, not just where it blows up. Never patch a symptom — swallowing
   the error, adding a retry, special-casing the input — without the underlying
   reason.
5. **Regression test first.** Write a test that FAILS on the current code and
   pins the correct behavior. Show it failing.
6. **Minimal fix.** The smallest change that addresses the root cause. Re-run
   the test (now green) and the surrounding suite. Show both outputs.
7. **Report:** root cause (1-2 sentences), the fix, the test now guarding it,
   and any nearby code with the same latent bug.

Address the root cause; never suppress the error to get green.
