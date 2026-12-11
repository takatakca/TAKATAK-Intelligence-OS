#!/usr/bin/env bash
# Independent local test of takatak-v1 scripts/container-healthcheck.cjs (PR #572) against a fake server.
# Usage: tools/pr572_healthcheck/run.sh /path/to/container-healthcheck.cjs   (needs Node 18+; never touches production)
set -uo pipefail
SCRIPT=${1:?path to container-healthcheck.cjs}
HERE=$(cd "$(dirname "$0")" && pwd); fails=0
run() { local mode=$1 expect=$2 port=$((40000 + RANDOM % 20000)) srv=""
  if [ "$mode" != "down" ]; then node "$HERE/fake-server.cjs" "$mode" "$port" >/dev/null 2>&1 & srv=$!; sleep 0.6; fi
  local start=$(date +%s%N); PORT=$port node "$SCRIPT" >/dev/null 2>/tmp/pr572-err.txt; local code=$?
  local ms=$(( ($(date +%s%N)-start)/1000000 )); [ -n "$srv" ] && { kill "$srv" 2>/dev/null; wait "$srv" 2>/dev/null; }
  if [ "$code" = "$expect" ]; then echo "PASS $mode exit=$code ${ms}ms"; else echo "FAIL $mode exit=$code expected=$expect"; fails=$((fails+1)); fi; }
run alive 0; run alive-db-down 0; run dead 1; run 503 1; run html 1; run slow 1; run down 1
[ $fails = 0 ] && echo "ALL 7 CASES PASSED" || { echo "$fails FAILED"; exit 1; }
