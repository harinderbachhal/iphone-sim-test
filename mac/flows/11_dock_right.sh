# How to move the Dock to the right side on Mac
# DUR=60
open_settings
settings_page "Desktop & Dock" "Dock position on screen" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_text "$SS" "position" AXPopUpButton || click_near "$SS" "Dock position on screen" AXPopUpButton
sleep 1.5
click_text "$SS" "Right" AXMenuItem
rest_pointer
sleep 6
O=$(defaults read com.apple.dock orientation 2>/dev/null)
if [ "$O" = "right" ]; then result PASS; else result "FAIL (dock $O)"; fi
sleep 4
