# How to turn on keyboard navigation on Mac
# DUR=60
open_settings
settings_page "Keyboard" "Keyboard navigation" || step "page Keyboard not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Keyboard navigation" AXCheckBox || click_text "$SS" "Keyboard navigation" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read -g AppleKeyboardUIMode 2>/dev/null)
S=$(switch_state "Keyboard navigation")
if [ "$V" = "2" ] || [ "$S" = "1" ]; then result PASS
else result "FAIL (keyboard navigation still off; value=$V switch=$S)"; fi
sleep 4
