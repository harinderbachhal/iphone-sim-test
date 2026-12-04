# How to turn on keyboard navigation on Mac
# DUR=60
open_settings
# run 47440974884: "Keyboard" is far down the sidebar (17_ax.txt:115, bbox 0,1080,0,0 = off screen), so the click found nothing.
# Select a visible row near the bottom, then press Down until the sidebar scrolls Keyboard into view (plain key via cliclick).
if ! ax find "$SS" "Keyboard" >/dev/null 2>&1; then
  click_text "$SS" "Login Password"
  for i in $(seq 1 12); do
    ax find "$SS" "Keyboard" >/dev/null 2>&1 && break
    press_key "Down arrow, scroll the sidebar" arrow-down; sleep 0.7
  done
fi
click_text "$SS" "Keyboard" || step "page Keyboard not drawn"
sleep 3
# the switch may sit below the fold of the Keyboard page: scroll the page until it is on screen; redraw once via General if the pane is stale
for round in 1 2; do
  for i in 1 2 3 4 5; do
    ax find "$SS" "Keyboard navigation" >/dev/null 2>&1 && break 2
    scroll_pane 5
  done
  step "Keyboard page did not show Keyboard navigation -> re-open via General"
  click_text "$SS" "General"; sleep 3; click_text "$SS" "Keyboard"; sleep 4
done
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Keyboard navigation" AXCheckBox || click_text "$SS" "Keyboard navigation" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read -g AppleKeyboardUIMode 2>/dev/null)
S=$(switch_state "Keyboard navigation")
if [ "$V" != "2" ] && [ "$V" != "3" ] && [ "$S" != "1" ]; then   # stale pane may have swallowed the click: once more
  step "still off -> click the switch again"
  click_near "$SS" "Keyboard navigation" AXCheckBox; rest_pointer; sleep 3
  V=$(defaults read -g AppleKeyboardUIMode 2>/dev/null); S=$(switch_state "Keyboard navigation")
fi
if [ "$V" = "2" ] || [ "$V" = "3" ] || [ "$S" = "1" ]; then result PASS
else result "FAIL (keyboard navigation still off; value=$V switch=$S)"; fi
sleep 4
