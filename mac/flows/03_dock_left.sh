# How to move the Dock to the left side on Mac
# DUR=50
open_settings
click_text "$SS" "Desktop & Dock" || open "x-apple.systempreferences:com.apple.Desktop-Settings.extension"
sleep 4
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
# macOS 26: label "Dock position on screen", pop-up shows "Bottom" with identifier "position" (run 5 dump)
click_text "$SS" "position" AXPopUpButton || click_near "$SS" "Dock position on screen" AXPopUpButton
sleep 1.5
click_text "$SS" "Left" AXMenuItem
sleep 4
if [ "$(defaults read com.apple.dock orientation 2>/dev/null)" = "left" ]; then result PASS; else result "FAIL (dock $(defaults read com.apple.dock orientation 2>/dev/null))"; fi
sleep 4
