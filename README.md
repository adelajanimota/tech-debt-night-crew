# Tech-Debt Night Crew

Night Shift hackathon entry (17-23 Dec 2026, WeMakeDevs x Sonar x Future AGI).
While the team sleeps, two Omega agents work the tech-debt queue:
**Watcher** triages safe, small fixes; **Fixer** hands each fix to Tirion;
tests must pass before anything commits, and nothing merges until the
SonarQube quality gate passes on `main`. You wake up to a morning report.

## Architecture

```mermaid
flowchart LR
    Q[queue.json<br/>safe-debt items] --> W[Watcher<br/>Omega agent]
    W -->|HANDOFF or SKIP + reason| F[Fixer<br/>Omega agent]
    F -->|one precise fix| T[Tirion<br/>Sonar coding agent]
    T --> D[diff in working copy]
    D --> TEST{node --test}
    TEST -->|green| C[commit + state saved]
    TEST -->|red| R[revert + skip logged]
    C --> S[SonarQube Cloud<br/>quality gate on main]
    C --> L[runs/night-run.log<br/>heartbeats + proof]
    L --> M[reports/morning-report.md]
```

- **Omega (Future AGI)** runs Watcher and Fixer as subagent commands
  (`omega subagent run --command agents/watcher.sh`), with durable sessions.
- **Tirion (Sonar)** makes every code change. No hand edits in the loop.
- **SonarQube Cloud** is the merge blocker: gate must pass on `main`.
- **State file** `runs/crew-state.json` makes the loop crash-safe.

## How it judges itself (Night Shift scoring map)

| Criterion | Points | Where the proof lives |
|---|---|---|
| Tirion + SonarQube | 25 | Tirion session ids in `runs/night-run.log`; Sonar gate passing on main |
| Omega | 25 | Two Omega agents handing off; 6h unattended log; pull-the-plug resume |
| Tools together | 20 | Watcher picks Sonar-style debt, Fixer/Tirion fixes, gate decides |
| Real-team trust | 20 | One safe fix at a time, tests before commit, skips with reasons, morning report |
| Demo | 10 | Video: Tirion building, agents working, plug pulled and resumed |

## Run it

```bash
npm test                 # behaviour tests for every module
./crew-loop.sh 3         # process 3 queue items, then stop
./crew-loop.sh           # whole queue
SLEEP_BETWEEN=2000 ./crew-loop.sh   # stretch items across a 6-hour night run
./reports/morning-report.sh         # regenerate reports/morning-report.md
```

Requirements: Node 22.18+, Omega CLI, Tirion CLI with a model provider,
and the local model proxy the agent scripts call. No secrets in this repo.

## Pull-the-plug test

```bash
./crew-loop.sh &         # start the crew
kill %1                  # pull the plug mid-run
./crew-loop.sh           # restart: resumes from runs/crew-state.json,
                         # completed items are never redone
```

Proof of a real kill/restart cycle is recorded in `runs/`.

## Safety rules

- One small fix at a time; exported names and behaviour never change.
- `== null` is left alone on purpose: it covers null and undefined.
- Red tests revert the fix automatically. Red Sonar gate blocks merge.
- Watcher may SKIP with a reason instead of forcing a risky fix.
