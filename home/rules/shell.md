---
paths:
  - "**/*.sh"
  - "**/*.bash"
---

# Shell rules (loads only when working with shell scripts)

- Bash unless POSIX `sh` is genuinely required. Start with `#!/usr/bin/env bash`
  and `set -euo pipefail` (drop `-e` only in scripts that inspect exit codes,
  like the hooks — and say why in a comment).
- Quote every expansion: `"$var"`, `"${arr[@]}"`. Use `[[ ]]`, not `[ ]`.
- Guard optional tools: `command -v jq >/dev/null || exit 0`. A hook or script
  must never crash because a tool is absent.
- Prefer `printf` over `echo` for anything with escapes, flags, or variables.
- shellcheck + shfmt run via hook/CI. Fix shellcheck findings rather than
  disabling them; if you must `# shellcheck disable=SCxxxx`, add a why on the
  same line.
- Hooks specifically: read stdin once; exit 0 = allow, exit 2 = block (stderr
  becomes the model's feedback). Keep them fast — PreToolUse/PostToolUse run on
  every matching call.
