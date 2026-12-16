# Fixer agent (Omega)
Role: receive a fix task from Watcher, invoke Tirion (`tirion --prompt`)
to make the change on a branch, wait for SonarQube quality gate.
Gate pass -> merge. Gate fail -> revert branch, log blocker, hand back
to Watcher. Never merges on a red gate.
