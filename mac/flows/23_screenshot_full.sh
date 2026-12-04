# How to take a screenshot on Mac
# DUR=50
open_finder
rest_pointer
press_code "Command-Shift-3, screenshot of the whole screen" 20 command shift
for i in $(seq 1 12); do ls "$HOME"/Desktop/Screenshot*.png >/dev/null 2>&1 && break; sleep 1; done
sleep 4
F=$(ls "$HOME"/Desktop/Screenshot*.png 2>/dev/null | head -1)
if [ -n "$F" ]; then result "PASS ($(basename "$F"))"; else result "FAIL (no screenshot file on the Desktop)"; fi
sleep 3
