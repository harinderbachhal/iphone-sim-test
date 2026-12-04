# How to open Force Quit on Mac
# DUR=45
press_code "Option-Command-Escape, Force Quit window" 53 command option
for i in $(seq 1 8); do
  osascript -e 'tell application "System Events" to get name of every window of every process' 2>/dev/null | grep -q "Force Quit Applications" && break; sleep 1
done
sleep 3
if osascript -e 'tell application "System Events" to get name of every window of every process' 2>/dev/null | grep -q "Force Quit Applications"; then result PASS
else result "FAIL (Force Quit window not shown)"; fi
sleep 4
press_code "Escape, close it" 53
sleep 2
