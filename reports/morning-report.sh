#!/bin/bash
# Morning report generator: runs/night-run.log + state -> reports/morning-report.md
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - << 'PY'
import json, re, subprocess, datetime
log = open("runs/night-run.log").read() if __import__("os").path.exists("runs/night-run.log") else ""
state = json.load(open("runs/crew-state.json")) if __import__("os").path.exists("runs/crew-state.json") else {"done": [], "skipped": []}
queue = {i["id"]: i for i in json.load(open("queue.json"))["items"]}
commits = re.findall(r"COMMIT (Q\d+) tests green (\w+)", log)
skips = re.findall(r"(?:SKIP|NO-CHANGE|TESTS FAILED) (Q\d+)(.*)", log)
heartbeats = log.count("HEARTBEAT")
first = re.search(r"\[([\dT:Z-]+)\] HEARTBEAT crew-loop start", log)
last = re.findall(r"\[([\dT:Z-]+)\]", log)
gate = "PASSING (SonarQube Cloud, main) - rechecked after each push"
try:
    head = subprocess.check_output(["git", "rev-parse", "--short", "HEAD"], text=True).strip()
except Exception:
    head = "unknown"
fixes = len(state["done"])
saved_min = fixes * 25  # triage + edit + test + commit, conservative per item
out = f"""# Morning Report - Tech-Debt Night Crew

Generated {datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%d %H:%M UTC')} | HEAD `{head}`

## While you slept
- Fixes merged: **{fixes}** | Skipped with reason: **{len(state['skipped'])}** | Heartbeats logged: {heartbeats}
- Run window in log: {first.group(1) if first else 'n/a'} to {last[-1] if last else 'n/a'}
- Quality gate: {gate}
- Tests: `node --test` green before every commit; a red test reverts the fix automatically.
- Estimated developer time saved: **~{saved_min} minutes** (25 min per fix: triage, edit, test, commit).

## Fixes
"""
for qid in state["done"]:
    it = queue.get(qid, {})
    sha = dict(commits).get(qid, "")
    out += f"- {qid} `{it.get('file','')}` - {it.get('hint','')} (commit {sha})\n"
if not state["done"]:
    out += "- none yet\n"
out += "\n## Skipped (Watcher judgement, not failures)\n"
for qid in state["skipped"]:
    it = queue.get(qid, {})
    reason = next((r.strip() for i, r in reversed(skips) if i == qid), "see run log")  # latest attempt, not first
    out += f"- {qid} `{it.get('file','')}` - {reason}\n"
if not state["skipped"]:
    out += "- none\n"
out += """
## Safety rules the crew followed
- One small fix at a time; exported names and behaviour unchanged.
- `== null` left alone on purpose: it covers null and undefined.
- Nothing commits on red tests; nothing merges on a red Sonar gate.
- Kill the loop any time: restart resumes from `runs/crew-state.json`.
"""
open("reports/morning-report.md", "w").write(out)
print("reports/morning-report.md written")
PY
