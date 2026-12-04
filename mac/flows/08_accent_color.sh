# How to change the accent color on Mac
# DUR=60
open_settings
settings_page "Appearance" "Text highlight color" || step "page Appearance not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_text "$SS" "Green" AXButton
rest_pointer
sleep 3
V=$(defaults read -g AppleAccentColor 2>/dev/null)
if [ "$V" = "3" ]; then result PASS
else result "FAIL (accent colour not Green; value=$V)"; fi
sleep 4
