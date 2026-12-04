#!/bin/bash
# Film every Mac tutorial in mac/flows/NN_*.sh, one clip each, from the same clean start.
# Per clip: <n>.mov (screen video with pointer), <n>.steps.txt (second-by-second what was clicked = trim/VO map),
# <n>_end.png, a PASS/FALLBACK/FAIL line in results.txt (checked from the Mac's real settings, not from "no error").
# ONLY="04 05 12" (env, workflow input `only`) films just those flow numbers (re-run of the failed ones); empty = all.
# A flow may carry a line `# PRE=<shell>`: run after the reset and BEFORE recording, so the filmed click really changes the setting.
OUT=${1:-out}; mkdir -p "$OUT/mac"
REPO=$(cd "$(dirname "$0")/.." && pwd); export REPO
RESULTS="$OUT/mac/results.txt"
source "$REPO/mac/lib.sh"

for f in "$REPO"/mac/flows/[0-9]*.sh; do
  CLIP=$(basename "$f" .sh)
  if [ -n "${ONLY// /}" ]; then case " $ONLY " in *" ${CLIP%%_*} "*) ;; *) continue;; esac; fi
  STEPS="$OUT/mac/$CLIP.steps.txt"; : > "$STEPS"
  DUR=$(grep -m1 '^# DUR=' "$f" | cut -d= -f2); DUR=${DUR:-60}; DUR=$(( DUR + 30 ))   # head-room; trimmed in the edit
  mac_reset
  PRE=$(grep -m1 '^# PRE=' "$f" | cut -d= -f2-)
  if [ -n "$PRE" ]; then echo "PRE: $PRE" >> "$OUT/mac/$CLIP.log"; ( eval "$PRE" ) >> "$OUT/mac/$CLIP.log" 2>&1; fi
  screencapture -v -C -x -V "$DUR" "$OUT/mac/$CLIP.mov" > "$OUT/mac/$CLIP.rec.txt" 2>&1 &
  REC=$!
  sleep 2
  if ! kill -0 "$REC" 2>/dev/null; then   # -C not accepted with -v: record without it
    echo "retry without -C" >> "$OUT/mac/$CLIP.rec.txt"
    screencapture -v -x -V "$DUR" "$OUT/mac/$CLIP.mov" >> "$OUT/mac/$CLIP.rec.txt" 2>&1 &
    REC=$!; sleep 2
  fi
  T0=$(date +%s)
  step "recording started ($DUR s max)"
  ( source "$f" ) >> "$OUT/mac/$CLIP.log" 2>&1 || result "FAIL (script error)"
  step "flow done"
  screencapture -x "$OUT/mac/${CLIP}_end.png"
  wait "$REC"
  ls -la "$OUT/mac/$CLIP.mov" >> "$OUT/mac/$CLIP.rec.txt" 2>&1 || result "NO VIDEO"
done
mac_reset
cat "$RESULTS"
