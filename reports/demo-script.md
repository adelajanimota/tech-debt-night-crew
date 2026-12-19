# Demo script + shot list — Tech-Debt Night Crew (≤3:00)

Record after the queue run finishes and morning report is regenerated.
Terminal: large font, dark theme, repo root. Pre-open: README (GitHub),
SonarQube project page, `reports/morning-report.md`, `runs/night-run.log`.
No secrets on screen. Voiceover lines are verbatim-safe; total spoken
words ≈ 330 ≈ 2:30 at calm pace, leaving room for pauses.

## Shot list + script

### 0:00–0:20 — Problem (screen: queue.json)
VO: "Every team has a tech-debt queue nobody touches. Small, safe fixes
that never make the sprint. Tech-Debt Night Crew works that queue while
the team sleeps."
Show: `cat queue.json` (10 items Q01–Q10).

### 0:20–0:45 — Architecture (screen: README mermaid diagram)
VO: "Two Omega agents run the night. Watcher triages one safe fix at a
time, or skips it with a reason. Fixer hands that fix to Tirion, Sonar's
coding agent. Tests must pass before anything commits, and nothing
merges until the SonarQube quality gate passes on main."
Show: README architecture + scoring map, slow scroll.

### 0:45–1:25 — Tirion live fix (screen: terminal)
VO: "Here is one real cycle. Watcher picks the item, Fixer briefs
Tirion, Tirion makes exactly one small change."
Run one queue item live (commands below) or play the recorded cycle.
Show the diff: `git diff` / commit. "Behaviour unchanged, tests green,
committed. A red test would have reverted it automatically."

### 1:25–1:55 — Handoff log (screen: runs/night-run.log)
VO: "Every handoff is logged with timestamps and heartbeats. Watcher
start, handoff, Fixer, Tirion session, tests, commit. Skips carry
reasons — judgement, not silence."
Show: `grep -E "WATCHER|HANDOFF|FIXER|COMMIT|SKIP" runs/night-run.log | tail -20`

### 1:55–2:25 — Pull the plug (screen: terminal, split or sequential)
VO: "Now the plug test. Kill the crew mid-run… restart it… it resumes
from its state file. Completed items are never redone."
Run: start loop, `kill %1`, restart, show RESUME line + state file.
(Record this on a scratch copy if the real queue is finished — see
safe sequence below. Never fake it: use a real kill/restart.)

### 2:25–2:50 — Morning report (screen: reports/morning-report.md)
VO: "You wake up to this: fixes merged, skips with reasons, gate status,
time saved. Eight of ten fixes merged, two skipped with reasons, about
three hours of developer time saved, zero risky changes."
Numbers final as of 19 Dec 2026 (8/10, ~200 minutes); recheck against
reports/morning-report.md if the queue runs again before recording.

### 2:50–3:00 — Gate green + close (screen: SonarQube project page)
VO: "SonarQube gate passing on main. Built with Tirion, run on Omega.
Tech-Debt Night Crew."
Show: gate PASSING, 0 bugs, 0 vulnerabilities. End card: repo URL.

## Safe recordable terminal sequence (run later, in order)

Preconditions: crew loop NOT running (`pgrep -f crew-loop` empty),
proxy up, working tree clean. For the live-fix and plug shots use a
scratch clone so the real repo/state is never disturbed:

```bash
# 0. Preflight (off camera)
cd ~/workspace/hunting/night-shift/tech-debt-night-crew
git status --short            # must be clean
pgrep -f crew-loop            # must be empty
npm test                      # 6/6 green

# 1. Problem shot
cat queue.json

# 2. Architecture shot: open README on GitHub in browser

# 3. Live fix shot (scratch copy, one item)
cp -r . /tmp/night-crew-demo && cd /tmp/night-crew-demo
# reset one item so the crew has work: edit runs/crew-state.json
# remove Q10 from done/skipped if present, then:
./crew-loop.sh 1
git log --oneline -3
git show --stat HEAD

# 4. Handoff log shot (real repo)
cd ~/workspace/hunting/night-shift/tech-debt-night-crew
grep -E "WATCHER|HANDOFF|FIXER|COMMIT|SKIP|HEARTBEAT" runs/night-run.log | tail -20

# 5. Pull-the-plug shot (scratch copy again)
cd /tmp/night-crew-demo
SLEEP_BETWEEN=600 ./crew-loop.sh &
sleep 20; kill %1; sleep 2
cat runs/crew-state.json
./crew-loop.sh 1              # RESUME line: finished items not redone

# 6. Morning report shot (real repo)
cd ~/workspace/hunting/night-shift/tech-debt-night-crew
./reports/morning-report.sh && cat reports/morning-report.md

# 7. Gate shot: SonarQube Cloud project page in browser
#    https://sonarcloud.io/project/overview?id=adelajanimota_tech-debt-night-crew

# Cleanup after recording
rm -rf /tmp/night-crew-demo
```

Rules: real kill/restart only, no staged logs; if a live cycle times
out on camera, keep the retry in the edit or use the recorded log —
honesty scores under real-team trust.
