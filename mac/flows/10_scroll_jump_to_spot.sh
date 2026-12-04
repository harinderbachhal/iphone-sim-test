# How to jump straight to the spot you click in a scroll bar on Mac
# DUR=60
open_settings
settings_page "Appearance" "Click in the scroll bar to" || step "page Appearance not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_text "$SS" "Jump to the spot that's clicked" AXRadioButton
rest_pointer
sleep 3
V=$(defaults read -g AppleScrollerPagingBehavior 2>/dev/null)
if [ "$V" = "1" ]; then result PASS
else result "FAIL (click-to-jump not set; value=$V)"; fi
sleep 4
