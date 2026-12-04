# How to hear a sound when you change the volume on Mac
# DUR=60
# PRE=defaults write -g com.apple.sound.beep.feedback -int 0
open_settings
settings_page "Sound" "Play feedback when volume is changed" || step "page Sound not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Play feedback when volume is changed" AXCheckBox || click_text "$SS" "Play feedback when volume is changed" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read -g com.apple.sound.beep.feedback 2>/dev/null)
S=$(switch_state "Play feedback when volume is changed")
if [ "$V" = "1" ] || [ "$S" = "1" ]; then result PASS
else result "FAIL (volume feedback still off; value=$V switch=$S)"; fi
sleep 4
