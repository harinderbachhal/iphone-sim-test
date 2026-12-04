# How to mute your Mac in System Settings
# DUR=60
open_settings
settings_page "Sound" "Output volume" || step "page Sound not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_text "$SS" "Mute" AXCheckBox
rest_pointer
sleep 3
M=$(osascript -e 'output muted of (get volume settings)' 2>/dev/null)
S=$(ax val "$SS" "Mute" AXCheckBox 2>/dev/null)
if [ "$M" = "true" ] || [ "$S" = "1" ]; then result PASS; else result "FAIL (not muted; muted=$M switch=$S)"; fi
sleep 4
