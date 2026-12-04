# How to show the status bar in Finder on Mac
# DUR=50
open_finder
press_code "Command-Slash, show status bar" 44 command
rest_pointer
sleep 3
V=$(defaults read com.apple.finder ShowStatusBar 2>/dev/null)
if [ "$V" = "1" ]; then result PASS; else result "FAIL (status bar off; value=$V)"; fi
sleep 4
