#!/bin/bash
# Fixer (Omega subagent command): reads Watcher handoff on stdin, hands the
# fix to Tirion (Sonar coding agent) via run-tirion.sh. Tirion edits the
# working copy; merge happens only after diff review + Sonar gate pass.
set -euo pipefail
HANDOFF="$(cat)"
cd "$(dirname "$0")/.."
echo "Fixer received handoff:"
echo "$HANDOFF"
echo "--- invoking Tirion ---"
"$HOME/workspace/tools/night-shift/run-tirion.sh" --prompt \
  "Apply exactly this one safe tech-debt fix and nothing else. $HANDOFF Edit the file in place, keep behaviour identical, do not commit. Then stop."
echo "--- diff after Tirion ---"
git diff -- src/sample-debt.js || true
