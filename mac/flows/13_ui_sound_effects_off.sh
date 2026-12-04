# How to turn off the Mac's interface sound effects
# DUR=60
open_settings
settings_page "Sound" "Play user interface sound effects" || step "page Sound not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Play user interface sound effects" AXCheckBox || click_text "$SS" "Play user interface sound effects" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read com.apple.systemsound com.apple.sound.uiaudio.enabled 2>/dev/null)
S=$(switch_state "Play user interface sound effects")
if [ "$V" = "0" ] || [ "$S" = "0" ]; then result PASS
else result "FAIL (interface sounds still on; value=$V switch=$S)"; fi
sleep 4
