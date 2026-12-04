#!/bin/bash
# Get the runner's Mac screen ready for filming: allow our click tools, full-HD screen if offered, clean desktop, no pop-ups.
# Everything is logged to $OUT/mac/prepare.txt so the next run can be fixed from the file, not guessed.
OUT=${1:-out}; mkdir -p "$OUT/mac"
REPO=$(cd "$(dirname "$0")/.." && pwd); export REPO
LOG="$OUT/mac/prepare.txt"; STEPS=$LOG; RESULTS="$OUT/mac/results.txt"; CLIP=prepare
source "$REPO/mac/lib.sh"
exec >>"$LOG" 2>&1
set -x

screencapture -x "$OUT/mac/prep_0_start.png"

# 1. let python (ax.py), cliclick, osascript and bash use Accessibility (the runner image does the same for its own tools)
NOW=$(date +%s)
for c in "$(realpath "$PY")" "$CLICLICK" /usr/bin/osascript /bin/bash /bin/zsh; do
  [ -n "$c" ] || continue
  for db in "/Library/Application Support/com.apple.TCC/TCC.db" "$HOME/Library/Application Support/com.apple.TCC/TCC.db"; do
    for svc in kTCCServiceAccessibility kTCCServicePostEvent kTCCServiceScreenCapture; do
      sudo sqlite3 "$db" "INSERT OR REPLACE INTO access VALUES('$svc','$c',1,2,4,1,NULL,NULL,0,'UNUSED',NULL,0,$NOW,NULL,NULL,'UNUSED',$NOW);" \
        || echo "tcc insert failed $svc $c $db"
    done
  done
done
echo "ax trusted: $(ax trusted)"

# 2. screen size: log every mode, switch to the biggest 16:9 one up to 1920 wide (1024x768 on the arm runner in test 1)
if command -v displayplacer >/dev/null; then
  displayplacer list > "$OUT/mac/display_modes.txt" 2>&1
  SID=$(grep -m1 -i "Persistent screen id" "$OUT/mac/display_modes.txt" | awk '{print $NF}')
  BEST=$("$PY" - "$OUT/mac/display_modes.txt" <<'EOF'
import re, sys
best = None
for m in re.finditer(r"res:(\d+)x(\d+)(?: hz:(\d+))?(?: color_depth:(\d+))?(?: scaling:(on|off))?", open(sys.argv[1]).read()):
    w, h = int(m.group(1)), int(m.group(2))
    if w <= 1920 and abs(w / h - 16 / 9) < 0.02 and m.group(5) != "on":
        if not best or w > best[0]:
            best = (w, h, m.group(3), m.group(4))
if best:
    s = f"res:{best[0]}x{best[1]}" + (f" hz:{best[2]}" if best[2] else "") + (f" color_depth:{best[3]}" if best[3] else "")
    print(s + " scaling:off")
EOF
)
  echo "screen id $SID best mode: $BEST"
  [ -n "$SID" ] && [ -n "$BEST" ] && displayplacer "id:$SID $BEST origin:(0,0) degree:0" || echo "displayplacer: no 16:9 mode"
  sleep 3
fi
echo "screen now: $(screen_size)"
system_profiler SPDisplaysDataType | grep -i -E "resolution|display type|ui looks"

# 3. clean desktop: no icons, no widgets, Dock at the bottom, normal pointer
defaults write com.apple.finder CreateDesktop false
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.dock orientation bottom
defaults write com.apple.dock show-recents -bool false
killall Finder Dock 2>/dev/null; sleep 3

# 4. the GitHub agent's "find devices on local networks" pop-up (seen on screen in test 1): press Don't Allow, retry a while
for i in 1 2 3; do dismiss_popups; sleep 3; done
screencapture -x "$OUT/mac/prep_1_after_popups.png"
ax press-any "Allow" && echo "a pop-up was still there: pressed Allow as last resort"

# 5. first launch of System Settings is slow on the runner: open it once here (not filmed) so the clips start fast
T=$(date +%s); open "x-apple.systempreferences:com.apple.Appearance-Settings.extension"
echo "warm-up window: $("$PY" "$AXPY" wait-window "System Settings" 240) after $(( $(date +%s) - T )) s"
screencapture -x "$OUT/mac/prep_1b_settings.png"
ax dump "System Settings" "$OUT/mac/prep_settings_ax.txt"
open_settings   # sizes + centres the window once; mac_reset then hides it

mac_reset
screencapture -x "$OUT/mac/prep_2_ready.png"
echo "prepare done"
