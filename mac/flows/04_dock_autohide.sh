# How to auto-hide the Dock on Mac
# DUR=60
open_settings
settings_page "Desktop & Dock" "Automatically hide and show the Dock" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Automatically hide and show the Dock" AXCheckBox || click_text "$SS" "Automatically hide and show the Dock" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read com.apple.dock autohide 2>/dev/null)
S=$(switch_state "Automatically hide and show the Dock")
if [ "$V" = "1" ] || [ "$S" = "1" ]; then result PASS
else result "FAIL (Dock auto-hide still off; value=$V switch=$S)"; fi
sleep 4
