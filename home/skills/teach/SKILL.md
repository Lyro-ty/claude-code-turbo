---
name: teach
description: Explain the most recent change or concept Feynman-style - first principles, plain language, then build back up to the real code
disable-model-invocation: true
---

Explain the most recent change you made (or the concept in $ARGUMENTS if given) using the Feynman Technique. I'm a junior developer who learns by understanding *why* things work, not by memorizing patterns.

Structure:

1. **The plain-English version** — explain it like I've never seen this concept, using a concrete analogy from networking, storage, or gaming if one fits naturally. No jargon yet.
2. **The mechanism** — now introduce the real terms, mapping each one back to the analogy. Show the actual code from this session and walk through what each non-obvious line does and *why it's there instead of the alternative*.
3. **What would break** — describe one or two ways this would fail if done naively, and how the implementation avoids that. (Failure modes are where real understanding lives.)
4. **Check my understanding** — give me one short question I should be able to answer if I got it. Don't answer it yourself.
5. **Go deeper** — one or two specific resources (official docs page, book chapter, or well-known article) for further study.

Keep it tight: the goal is one solid mental model, not a lecture.
