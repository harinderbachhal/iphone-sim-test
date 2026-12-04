#!/bin/bash
# Screenshot every screen of the Settings list (top level + a few big pages), scrolling until the bottom.
# Usage: survey.sh <udid> <outdir>
UDID=$1; OUT=$2; mkdir -p "$OUT"
printf 'appId: com.apple.Preferences\n---\n- scroll\n' > /tmp/scroll.yaml
for page in "" "General" "Accessibility" "Privacy & Security" "Apps"; do
  tag=$(echo "${page:-top}" | tr -cd 'A-Za-z')
  {
    printf 'appId: com.apple.Preferences\n---\n- launchApp:\n    stopApp: true\n- runFlow: %s/flows/common/clear_popups.yaml\n- waitForAnimationToEnd\n' "$PWD"
    [ -n "$page" ] && printf -- '- scrollUntilVisible:\n    element: "%s"\n    direction: DOWN\n- tapOn: "%s"\n- waitForAnimationToEnd\n' "$page" "$page"
  } > /tmp/open.yaml
  maestro test /tmp/open.yaml > "$OUT/${tag}_open.log" 2>&1 || { echo "$tag: could not open" >> "$OUT/survey.txt"; continue; }
  prev=""
  for i in $(seq -w 1 12); do
    xcrun simctl io "$UDID" screenshot "$OUT/${tag}_$i.png" >/dev/null 2>&1
    sum=$(md5 -q "$OUT/${tag}_$i.png")
    if [ "$sum" = "$prev" ]; then rm "$OUT/${tag}_$i.png"; break; fi
    prev=$sum
    maestro test /tmp/scroll.yaml >/dev/null 2>&1
  done
  echo "$tag: $(ls "$OUT"/${tag}_*.png | wc -l) screens" >> "$OUT/survey.txt"
done
