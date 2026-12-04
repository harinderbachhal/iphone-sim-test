# How to move the Dock to the left side on Mac
# DUR=50
open_settings
click_text "$SS" "Desktop & Dock" || open "x-apple.systempreferences:com.apple.Desktop-Settings.extension"
sleep 4
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
# macOS 26: label "Dock position on screen", pop-up shows "Bottom" with identifier "position" (run 5 dump)
click_text "$SS" "position" AXPopUpButton || click_near "$SS" "Dock position on screen" AXPopUpButton
sleep 1.5
DOCKPID=$(pgrep -x Dock)
click_text "$SS" "Left" AXMenuItem
# run 6: the pop-up showed "Left" for ~10 s, then went back to "Bottom" and the Dock never moved. Log why (Dock crash/restart?)
for t in 1 3 6 10; do sleep $t; step "after Left +${t}s: orientation=$(defaults read com.apple.dock orientation 2>&1) dock pid $DOCKPID -> $(pgrep -x Dock)"; done
if [ "$(defaults read com.apple.dock orientation 2>/dev/null)" = "left" ]; then result PASS; else result "FAIL (dock $(defaults read com.apple.dock orientation 2>/dev/null))"; fi
sleep 4
