#!/bin/bash
# Watcher (Omega subagent command): task on stdin names one queue item + file.
# Inspects the file, asks free GLM via local proxy (vault key, $0) to pick the
# safest fix, prints HANDOFF for Fixer, or SKIP with reason. Never edits code.
set -euo pipefail
TASK="$(cat)"
cd "$(dirname "$0")/.."
FILE="$(printf '%s' "$TASK" | sed -n 's/^file:[[:space:]]*//p' | head -1)"
FILE="${FILE:-src/sample-debt.js}"
python3 - "$TASK" "$FILE" << 'PY'
import json, sys, urllib.request
task, path = sys.argv[1], sys.argv[2]
content = open(path).read()
prompt = (
    "You are Watcher, a tech-debt triage agent. Task:\n" + task + "\n"
    "File " + path + ":\n" + content + "\n"
    "Pick the single safest small fix for this queue item only. "
    "Never change exported names or behaviour. Note: == null is intentional "
    "(covers null and undefined) and must not become === null. "
    "If no safe fix exists, reply exactly: SKIP\\nreason: <one line>. "
    "Otherwise reply in exactly this format:\n"
    "HANDOFF TO FIXER\nfile: " + path + "\nfix: <one precise line>\n"
    "reason: <one line>\nrisk: low"
)
body = json.dumps({"model": "z-ai/glm-5.3:free",
    "messages": [{"role": "user", "content": prompt}], "max_tokens": 1200}).encode()
req = urllib.request.Request("http://127.0.0.1:18787/v1/chat/completions",
    data=body, headers={"Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=180) as r:
    data = json.load(r)
msg = data["choices"][0]["message"]
print(msg.get("content") or msg.get("reasoning") or "NO OUTPUT")
PY
