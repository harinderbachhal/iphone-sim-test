# How to stop Dock icons bouncing on Mac
# DUR=60
open_settings
settings_page "Desktop & Dock" "Animate opening applications" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Animate opening applications" AXCheckBox || click_text "$SS" "Animate opening applications" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read com.apple.dock launchanim 2>/dev/null)
S=$(switch_state "Animate opening applications")
if [ "$V" = "0" ] || [ "$S" = "0" ]; then result PASS
else result "FAIL (launch animation still on; value=$V switch=$S)"; fi
sleep 4
