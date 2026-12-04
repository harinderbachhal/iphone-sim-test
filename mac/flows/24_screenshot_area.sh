# How to screenshot just part of the screen on Mac
# DUR=50
open_finder
press_code "Command-Shift-4, crosshair for a part of the screen" 21 command shift
sleep 2
# run 47440974884: cliclick refused the second "-e" in the middle ("Unrecognized action shortcut -e"), so no drag happened. One -e at the start only.
"$CLICLICK" -e 300 m:560,260 w:300 dd:560,260 dm:700,330 dm:900,450 dm:1100,560 w:300 du:1100,560
step "drag a box and let go"
for i in $(seq 1 12); do ls "$HOME"/Desktop/Screenshot*.png >/dev/null 2>&1 && break; sleep 1; done
rest_pointer
sleep 4
F=$(ls "$HOME"/Desktop/Screenshot*.png 2>/dev/null | head -1)
if [ -n "$F" ]; then result "PASS ($(basename "$F"))"; else result "FAIL (no area screenshot file)"; fi
sleep 3
