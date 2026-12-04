# How to show hidden files on Mac
# DUR=50
open_finder "$HOME"
press_code "Command-Shift-Period, show hidden files" 47 command shift
rest_pointer
sleep 4
V=$(defaults read com.apple.finder AppleShowAllFiles 2>/dev/null)
case "$V" in 1|true|YES) H=1;; *) H=0;; esac
if [ "$H" = 1 ] || ax find Finder "." >/dev/null 2>&1; then result PASS; else result "FAIL (hidden files still hidden; value=$V)"; fi
sleep 4
