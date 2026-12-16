# Tech-Debt Night Crew

Night Shift hackathon entry (16-23 Dec 2026). While the team sleeps, two
Omega agents work the tech-debt queue: **Watcher** reads SonarQube Cloud
issues and picks safe, small fixes; **Fixer** hands each fix to Tirion,
and nothing merges until the SonarQube quality gate passes. A morning
report summarises what changed, what was blocked, and why.

- Omega (Future AGI): agent runtime, crash-resume, 6-hour unattended run
- Tirion (Sonar): coding agent for every code change
- SonarQube Cloud: quality gate on main, merge blocker

## Run
See `agents/` for agent definitions and `runs/` for unattended run logs.
Morning reports land in `reports/`.
