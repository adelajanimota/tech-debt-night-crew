# Feedback form draft — Tirion + Omega (Night Shift)

Honest answers from real build experience, 16–17 Dec 2026.
Copy into the official form at submission; adjust numbers to final run.
Adelaja approves exact text before submitting.

## What did you build?
Tech-Debt Night Crew: two Omega agents (Watcher triages safe tech-debt
fixes, Fixer briefs Tirion) work a queue overnight; tests gate every
commit, SonarQube quality gate gates merge, morning report at wake-up.

## Tirion — what worked
- Once a model provider was connected, Tirion made precise one-item
  fixes exactly as briefed (var→const, ==→===, unused var removal,
  repeated literal→constant), no scope creep, behaviour preserved.
- Headless `--prompt` mode with session ids and token/cost summary made
  it easy to embed in an unattended loop and audit afterwards.
- Fast on a free model: a full fix cycle in about 1–2 minutes, $0 cost
  on the free tier we used.

## Tirion — what broke / friction
- Provider setup was the hardest step. Our OpenRouter key lived in a
  secure vault that cannot export keys, and Tirion keeps credentials in
  its own store, so we had to build a localhost proxy and point Tirion
  at it with OPENROUTER_BASE_URL / OPENAI_BASE_URL env vars. That worked,
  but base-URL override is not documented in config schema (`endpoint`
  in provider profile is rejected as unknown) — we found env vars by
  trial.
- Tirion refuses to run when its home directory is group-writable
  (shared VM home). Correct security instinct, but the error cost us
  time; a documented TIRION_HOME-style override would help.
- A 1B local model via Ollama connected fine but produced garbled
  output — route worked, model unusable. Clearer minimum-model guidance
  in doctor output would save a cycle.

## Tirion — what's missing
- Documented custom OpenAI-compatible endpoint in provider profile
  config (base URL + dummy-key mode for local proxies).
- A machine-readable result mode (JSON: diff, files touched, tests run)
  for embedding in agent loops; we parse stdout today.
- Built-in SonarQube issue import: "fix issue KEY" as a first-class
  prompt would close the loop our Watcher currently hand-builds.

## Omega — what worked
- `omega subagent run --command` was the winning route: Watcher and
  Fixer as plain shell commands with durable sessions, task on stdin,
  handoff on stdout. Simple, composable, easy to log.
- `omega init` scaffold gave a credible project structure fast.
- Crash-resume story is real at the loop level: our state file plus
  Omega sessions meant a killed run resumed without redoing work.

## Omega — what broke / friction
- `omega agents run --model openrouter:...` ignores
  OPENROUTER_BASE_URL / OPENAI_BASE_URL and calls the real endpoint, so
  our vault-proxy route 401'd. No documented custom-endpoint option for
  vendor models; that forced the subagent-command design.
- The 120-second subagent cap bit us repeatedly: a slow free model made
  Watcher time out, and a timeout once passed as a valid handoff until
  we added validation + retry. Configurable cap, or a distinct timeout
  exit code, would help.
- Free-model rate limits (HTTP 429) surfaced as generic timeouts in our
  log; clearer error propagation from the model layer would make
  overnight runs easier to trust and debug.

## Omega — what's missing
- Custom base URL per vendor (proxy/gateway support) for agents run.
- First-class two-agent handoff primitive with typed payloads; we pass
  text on stdin and validate by hand.
- A built-in overnight scheduler/heartbeat: we wrote our own loop,
  spacing, heartbeats and morning report around Omega.

## The two tools together
The gate loop is the product: Watcher picks Sonar-style debt, Tirion
fixes, tests decide commit, SonarQube gate decides merge. When both
tools were connected it felt like one system. The seams are all in
provider/endpoint configuration, not in the agent or coding quality.

## Would you use them again?
Yes. Tirion for scoped fixes inside automation, Omega subagents for
long-running crews — especially if custom endpoints and timeout
controls land.
