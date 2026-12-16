#!/bin/bash
# Fixer (Omega subagent command): Watcher handoff on stdin -> Tirion edits the
# named file in place. Loop commits only after tests pass; Sonar gate is the
# merge blocker on main.
set -euo pipefail
HANDOFF="$(cat)"
cd "$(dirname "$0")/.."
FILE="$(printf '%s' "$HANDOFF" | sed -n 's/^file:[[:space:]]*//p' | head -1)"
FILE="${FILE:-src/sample-debt.js}"
echo "Fixer received handoff:"
echo "$HANDOFF"
echo "--- invoking Tirion ---"
timeout 105 "$HOME/workspace/tools/night-shift/run-tirion.sh" --prompt \
  "Apply exactly this one safe tech-debt fix and nothing else. $HANDOFF Edit $FILE in place, keep behaviour and exported names identical, do not commit, do not edit tests. Then stop."
echo "--- diff after Tirion ---"
git diff -- "$FILE" || true
