#!/bin/bash
# Dispatch the Mac batch on GitHub, wait for it, retry when no Mac was ever given (max 3 tries), download + delete the run,
# and write H:\MacUpgrade\runs\LAST_RUN.txt (run id, conclusion, results.txt lines).
# Usage: bash dispatch_and_fetch.sh [runner] [only] [survey]
#   runner  macos-26 (default, Apple chip) | macos-26-intel
#   only    flow numbers to film, e.g. "04 05 12" (default: all)
#   survey  true|false (default false)
# Run it DETACHED (no one waits on it). Log: H:\MacUpgrade\runs\dispatch_<time>.log is written by the caller's redirect.
set -u
REPO=harinderbachhal/iphone-sim-test
RUNNER=${1:-macos-26}; ONLY=${2:-}; SURVEY=${3:-false}
HERE=$(cd "$(dirname "$0")" && pwd)
LAST="H:/MacUpgrade/runs/LAST_RUN.txt"
mkdir -p "H:/MacUpgrade/runs"
ID=""; CONC="never dispatched"
for TRY in 1 2 3; do
  echo "== try $TRY: dispatch runner=$RUNNER only='$ONLY' survey=$SURVEY ($(date -u +%H:%M:%S)Z)"
  SINCE=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  if ! gh workflow run mac.yml -R "$REPO" -f runner="$RUNNER" -f only="$ONLY" -f survey="$SURVEY"; then
    echo "dispatch failed"; CONC="dispatch failed"; sleep 30; continue
  fi
  ID=""
  for i in $(seq 1 20); do   # the new run takes a few seconds to appear
    sleep 6
    ID=$(gh run list -R "$REPO" --workflow mac.yml --event workflow_dispatch --limit 5 --json databaseId,createdAt \
         --jq "[.[] | select(.createdAt >= \"$SINCE\")] | sort_by(.createdAt) | last | .databaseId // empty" 2>/dev/null)
    [ -n "$ID" ] && break
  done
  [ -n "$ID" ] || { echo "no run id found"; CONC="no run id"; continue; }
  echo "run id $ID"
  gh run watch "$ID" -R "$REPO" --interval 60 >/dev/null 2>&1
  CONC=$(gh run view "$ID" -R "$REPO" --json conclusion --jq .conclusion 2>/dev/null)
  STEPS=$(gh run view "$ID" -R "$REPO" --json jobs --jq '[.jobs[].steps[]? | select(.conclusion != null and .conclusion != "" and .conclusion != "skipped")] | length' 2>/dev/null)
  echo "run $ID ended: conclusion=$CONC finished_steps=${STEPS:-0}"
  # "not acquired" / cancelled before any step ran = no Mac was given: delete that run and dispatch again
  if [ "${STEPS:-0}" -eq 0 ]; then
    echo "no machine ever started a step -> retry"; gh run delete "$ID" -R "$REPO" >/dev/null 2>&1
    continue
  fi
  break
done
if [ -n "$ID" ] && [ "${STEPS:-0}" -gt 0 ]; then
  bash "$HERE/fetch_and_delete.sh" "$ID"
fi
{
  echo "run_id: ${ID:-none}"
  echo "conclusion: $CONC"
  echo "finished: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "--- results.txt ---"
  cat "H:/MacUpgrade/runs/$ID/mac/mac/results.txt" 2>/dev/null || echo "(no results.txt downloaded)"
} > "$LAST"
cat "$LAST"
