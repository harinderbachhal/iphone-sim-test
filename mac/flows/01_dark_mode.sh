# How to turn on Dark Mode on Mac
# DUR=45
open_settings
click_text "$SS" "Appearance" || open "x-apple.systempreferences:com.apple.Appearance-Settings.extension"
sleep 2
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null &
click_text "$SS" "Dark" AXButton || click_text "$SS" "Dark" AXRadioButton || click_text "$SS" "Dark"
sleep 3
if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then result PASS
else
  ax press "$SS" "Dark" >/dev/null 2>&1; sleep 2
  if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then result "FALLBACK (AXPress, no visible click)"; else result "FAIL (still light)"; fi
fi
sleep 4
wait
