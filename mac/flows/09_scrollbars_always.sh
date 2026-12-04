# How to always show scroll bars on Mac
# DUR=60
open_settings
settings_page "Appearance" "Show scroll bars" || step "page Appearance not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_text "$SS" "Always" AXRadioButton
rest_pointer
sleep 3
V=$(defaults read -g AppleShowScrollBars 2>/dev/null)
if [ "$V" = "Always" ]; then result PASS
else result "FAIL (scroll bars not set to Always; value=$V)"; fi
sleep 4
