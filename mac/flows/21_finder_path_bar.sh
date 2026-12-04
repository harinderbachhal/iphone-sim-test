# How to show the path bar in Finder on Mac
# DUR=50
open_finder
press_code "Option-Command-P, show path bar" 35 command option
rest_pointer
sleep 3
V=$(defaults read com.apple.finder ShowPathbar 2>/dev/null)
if [ "$V" = "1" ]; then result PASS; else result "FAIL (path bar off; value=$V)"; fi
sleep 4
