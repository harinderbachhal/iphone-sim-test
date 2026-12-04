# How to switch the Mac clock to 24-hour time
# DUR=60
open_settings
settings_page "General" "Date & Time" || step "General not drawn"
click_text "$SS" "Date & Time" AXButton
wait_for "24-hour time" 40
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "24-hour time" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read -g AppleICUForce24HourTime 2>/dev/null)
S=$(switch_state "24-hour time")
if [ "$V" = "1" ] || [ "$S" = "1" ]; then result PASS; else result "FAIL (24-hour time off; value=$V switch=$S)"; fi
sleep 4
