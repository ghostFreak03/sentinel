#!/bin/bash
# Show how a training run is going.
#
# Usage: scripts/progress.sh [run_name]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RUN="${1:-act_transfer_cube_v1}"
LOG="$ROOT/logs/$RUN.log"

if [ ! -f "$LOG" ]; then
  echo "No log at $LOG"
  exit 1
fi

if pgrep -f "job_name=$RUN" > /dev/null; then
  echo "Status: running"
else
  echo "Status: not running"
fi

echo
echo "Latest training line:"
tr '\r' '\n' < "$LOG" | grep -E "step:[0-9]+[KM]? " | tail -1 || echo "  none yet"

echo
echo "Simulator tests so far:"
# Each test ends with one long log line holding "Suite overall aggregated".
# Pull out the three numbers that matter and the training step it followed.
tr '\r' '\n' < "$LOG" | awk '
  match($0, /step:[0-9]+[KM]?/) { step = substr($0, RSTART + 5, RLENGTH - 5) }
  /Suite overall aggregated/ {
    n = ""; s = ""; p = ""
    if (match($0, /.n_episodes.: [0-9]+/))  { n = substr($0, RSTART, RLENGTH); sub(/.*: /, "", n) }
    if (match($0, /.n_success.: [0-9]+/))   { s = substr($0, RSTART, RLENGTH); sub(/.*: /, "", s) }
    if (match($0, /.pc_success.: [0-9.]+/)) { p = substr($0, RSTART, RLENGTH); sub(/.*: /, "", p) }
    printf "  after step %s: passed %s of %s attempts (%s%%)\n", step, s, n, p
    found = 1
  }
  END { if (!found) print "  none yet" }'

echo
echo "Checkpoints:"
ls "$ROOT/outputs/train/$RUN/checkpoints" 2>/dev/null || echo "  none yet"
