#!/bin/bash
# Watcher (Omega subagent command): reads task on stdin, inspects the debt
# file, asks the model via the local OpenRouter proxy (vault key, $0 free
# model) to pick ONE safe fix, prints a handoff for Fixer. Never edits code.
set -euo pipefail
TASK="$(cat)"
cd "$(dirname "$0")/.."
FILE_CONTENT="$(cat src/sample-debt.js)"
python3 - "$TASK" "$FILE_CONTENT" << 'PY'
import json, sys, urllib.request
task, content = sys.argv[1], sys.argv[2]
prompt = (
    "You are Watcher, a tech-debt triage agent. Task: " + task + "\n"
    "File src/sample-debt.js:\n" + content + "\n"
    "Pick the single safest small fix (prefer: var->const/let, == -> ===, "
    "remove dead code). Reply in exactly this format:\n"
    "HANDOFF TO FIXER\nfile: src/sample-debt.js\nfix: <one line>\n"
    "reason: <one line>\nrisk: low"
)
body = json.dumps({
    "model": "z-ai/glm-5.3:free",
    "messages": [{"role": "user", "content": prompt}],
    "max_tokens": 3000,
}).encode()
req = urllib.request.Request(
    "http://127.0.0.1:18787/v1/chat/completions", data=body,
    headers={"Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=180) as r:
    data = json.load(r)
msg = data["choices"][0]["message"]
print(msg.get("content") or msg.get("reasoning") or "NO OUTPUT")
PY
