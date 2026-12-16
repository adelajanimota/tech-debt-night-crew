#!/bin/bash
# Tech-Debt Night Crew loop.
# Watcher (Omega) picks the next queue item -> Fixer (Omega) hands it to
# Tirion -> tests run -> commit only if tests pass -> state saved.
# Kill it any time: on restart it resumes from runs/crew-state.json and
# never redoes a completed item. That is the pull-the-plug proof.
#
# Usage: ./crew-loop.sh [max-items]   (default: whole queue)
# Env:   SLEEP_BETWEEN=seconds between items (default 5; use ~2000 for 6h run)
set -uo pipefail
cd "$(dirname "$0")"
OMEGA="$HOME/workspace/tools/night-shift/omega-install/node_modules/.bin/omega"
LOG="runs/night-run.log"
STATE="runs/crew-state.json"
MAX_ITEMS="${1:-99}"
SLEEP_BETWEEN="${SLEEP_BETWEEN:-5}"
mkdir -p runs reports
[ -f "$STATE" ] || echo '{"done":[],"skipped":[]}' > "$STATE"

ts() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }
log() { echo "[$(ts)] $*" | tee -a "$LOG"; }

log "HEARTBEAT crew-loop start pid=$$ max_items=$MAX_ITEMS sleep_between=${SLEEP_BETWEEN}s"
log "RESUME state: $(cat "$STATE")"

done_count=0
while [ "$done_count" -lt "$MAX_ITEMS" ]; do
  ITEM="$(python3 - << 'PY'
import json
q = json.load(open("queue.json"))["items"]
s = json.load(open("runs/crew-state.json"))
seen = set(s["done"]) | set(s["skipped"])
for it in q:
    if it["id"] not in seen:
        print(it["id"] + "|" + it["file"] + "|" + it["hint"])
        break
PY
)"
  if [ -z "$ITEM" ]; then
    log "QUEUE EMPTY all items done or skipped"
    break
  fi
  ID="${ITEM%%|*}"; REST="${ITEM#*|}"; FILE="${REST%%|*}"; HINT="${REST#*|}"
  log "HEARTBEAT alive pid=$$ next=$ID"
  log "WATCHER start $ID file=$FILE hint=$HINT"
  HANDOFF="$("$OMEGA" subagent run --command ./agents/watcher.sh \
    --task "Queue item $ID. Hint: $HINT
file: $FILE" 2>>"$LOG")"
  echo "$HANDOFF" >> "$LOG"
  if ! printf '%s' "$HANDOFF" | grep -qE 'HANDOFF TO FIXER|^SKIP'; then
    log "RETRY $ID Watcher output invalid (likely Omega 120s cap), trying once more"
    HANDOFF="$("$OMEGA" subagent run --command ./agents/watcher.sh \
      --task "Queue item $ID. Hint: $HINT
file: $FILE" 2>>"$LOG")"
    echo "$HANDOFF" >> "$LOG"
  fi
  if ! printf '%s' "$HANDOFF" | grep -qE 'HANDOFF TO FIXER|^SKIP'; then
    log "SKIP $ID reason: Watcher timed out twice, item left for next night"
    python3 -c "
import json; s=json.load(open('$STATE')); s['skipped'].append('$ID'); json.dump(s,open('$STATE','w'),indent=1)"
    done_count=$((done_count+1))
    continue
  fi
  if printf '%s' "$HANDOFF" | grep -q '^SKIP'; then
    log "SKIP $ID $(printf '%s' "$HANDOFF" | grep -i '^reason:' | head -1)"
    python3 -c "
import json; s=json.load(open('$STATE')); s['skipped'].append('$ID'); json.dump(s,open('$STATE','w'),indent=1)"
    done_count=$((done_count+1))
    continue
  fi
  log "FIXER start $ID"
  "$OMEGA" subagent run --command ./agents/fixer.sh --task "$HANDOFF" >> "$LOG" 2>&1
  if git diff --quiet -- "$FILE"; then
    log "RETRY $ID no edit on first Fixer pass (Omega 120s cap), trying once more"
    "$OMEGA" subagent run --command ./agents/fixer.sh --task "$HANDOFF" >> "$LOG" 2>&1
  fi
  if git diff --quiet -- "$FILE"; then
    log "NO-CHANGE $ID Tirion made no edit, marking skipped"
    python3 -c "
import json; s=json.load(open('$STATE')); s['skipped'].append('$ID'); json.dump(s,open('$STATE','w'),indent=1)"
    done_count=$((done_count+1))
    continue
  fi
  if node --test >> "$LOG" 2>&1; then
    git add "$FILE" queue.json runs/crew-state.json 2>/dev/null || git add "$FILE"
    git commit -q -m "Night crew $ID: $HINT (Watcher->Fixer->Tirion, tests green)" -- "$FILE" || true
    log "COMMIT $ID tests green $(git rev-parse --short HEAD)"
    python3 -c "
import json; s=json.load(open('$STATE')); s['done'].append('$ID'); json.dump(s,open('$STATE','w'),indent=1)"
  else
    log "TESTS FAILED $ID reverting $FILE"
    git checkout -- "$FILE"
    python3 -c "
import json; s=json.load(open('$STATE')); s['skipped'].append('$ID'); json.dump(s,open('$STATE','w'),indent=1)"
  fi
  done_count=$((done_count+1))
  log "HEARTBEAT item $ID finished, sleeping ${SLEEP_BETWEEN}s"
  sleep "$SLEEP_BETWEEN"
done
log "HEARTBEAT crew-loop stop pid=$$ processed=$done_count state: $(cat "$STATE")"
./reports/morning-report.sh >> "$LOG" 2>&1 || true
