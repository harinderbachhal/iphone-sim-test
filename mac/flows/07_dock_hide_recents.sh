# How to hide recent apps in the Dock on Mac
# DUR=60
# PRE=defaults write com.apple.dock show-recents -bool true; killall Dock; sleep 4
open_settings
settings_page "Desktop & Dock" "Show suggested and recent apps in Dock" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
# run 47440974884: the pane showed the previous clip's cached switch states (07_end.png: Animate off from clip 06, recents off),
# so the click flipped a stale OFF to ON and the setting stayed 1. If the switch on screen disagrees with the real
# setting, leave the page and come back once so it redraws.
ACT=$(defaults read com.apple.dock show-recents 2>/dev/null); S0=$(switch_state "Show suggested and recent apps in Dock")
if [ -n "$S0" ] && [ "$S0" != "$ACT" ]; then
  step "pane is stale (switch=$S0 setting=$ACT) -> redraw via General"
  click_text "$SS" "General"; sleep 3
  settings_page "Desktop & Dock" "Show suggested and recent apps in Dock" || step "page Desktop & Dock not drawn"
fi
click_near "$SS" "Show suggested and recent apps in Dock" AXCheckBox || click_text "$SS" "Show suggested and recent apps in Dock" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read com.apple.dock show-recents 2>/dev/null)
if [ "$V" = "1" ]; then   # still on: the click met a stale switch, click once more so it ends off
  step "still on -> click the switch again"
  click_near "$SS" "Show suggested and recent apps in Dock" AXCheckBox
  rest_pointer; sleep 3
  V=$(defaults read com.apple.dock show-recents 2>/dev/null)
fi
S=$(switch_state "Show suggested and recent apps in Dock")
if [ "$V" = "0" ] || [ "$S" = "0" ]; then result PASS
else result "FAIL (recent apps still shown; value=$V switch=$S)"; fi
sleep 4
