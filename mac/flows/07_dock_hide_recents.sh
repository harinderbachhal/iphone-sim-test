# How to hide recent apps in the Dock on Mac
# DUR=60
# PRE=defaults write com.apple.dock show-recents -bool true; killall Dock; sleep 4
open_settings
settings_page "Desktop & Dock" "Show suggested and recent apps in Dock" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Show suggested and recent apps in Dock" AXCheckBox || click_text "$SS" "Show suggested and recent apps in Dock" AXCheckBox
rest_pointer
sleep 3
V=$(defaults read com.apple.dock show-recents 2>/dev/null)
S=$(switch_state "Show suggested and recent apps in Dock")
if [ "$V" = "0" ] || [ "$S" = "0" ]; then result PASS
else result "FAIL (recent apps still shown; value=$V switch=$S)"; fi
sleep 4
