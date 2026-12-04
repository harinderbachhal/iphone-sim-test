#!/bin/bash
# Wait for a GitHub run, download its videos to H:\MacUpgrade\runs\<run id>, then delete the run
# (its logs and its downloadable files) from GitHub so nothing stays public there.
# Usage: bash fetch_and_delete.sh <run_id>
set -u
REPO=harinderbachhal/iphone-sim-test
RUN=$1
DEST="H:/MacUpgrade/runs/$RUN"
gh run watch "$RUN" -R "$REPO" --interval 60 > /dev/null 2>&1
gh run view "$RUN" -R "$REPO" --json conclusion,jobs --jq '.conclusion, (.jobs[].steps[] | "\(.name): \(.conclusion)")'
mkdir -p "$DEST"
if gh run download "$RUN" -R "$REPO" -D "$DEST"; then
  echo "downloaded to $DEST"
  gh run delete "$RUN" -R "$REPO" && echo "deleted run $RUN from GitHub"
else
  echo "DOWNLOAD FAILED - run kept on GitHub"
fi
