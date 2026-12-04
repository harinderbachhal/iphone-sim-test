# How to open the screen recording toolbar on Mac
# DUR=45
press_code "Command-Shift-5, screenshot and recording toolbar" 23 command shift
sleep 5
if pgrep -fq "screencaptureui|Screenshot.app"; then result PASS; else result "FAIL (toolbar process not found)"; fi
sleep 4
press_code "Escape, close the toolbar" 53
sleep 2
