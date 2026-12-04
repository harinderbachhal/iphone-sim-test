# How to turn on Dark Mode on Mac
# DUR=60
open_settings
click_text "$SS" "Appearance" || open "x-apple.systempreferences:com.apple.Appearance-Settings.extension"
# run 5 (Intel): the Appearance page stayed blank right after the click -> give it time, then re-open it once
for i in 1 2 3 4 5 6; do ax find "$SS" "Dark" >/dev/null 2>&1 && break; sleep 3; done
if ! ax find "$SS" "Dark" >/dev/null 2>&1; then click_text "$SS" "Accessibility"; sleep 2; click_text "$SS" "Appearance"; sleep 8; fi
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_text "$SS" "Dark" AXButton || click_text "$SS" "Dark" AXRadioButton || click_text "$SS" "Dark" AXCheckBox || click_text "$SS" "Dark"
"$CLICLICK" -e 250 m:+0,+160   # run 7: resting on the button pops a tooltip over the picture
sleep 3
if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then result PASS
else result "FAIL (still light)"; fi
sleep 4
