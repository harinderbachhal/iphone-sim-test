# How to turn on Stage Manager on Mac
# DUR=60
open_settings
settings_page "Desktop & Dock" "Stage Manager" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
click_near "$SS" "Stage Manager" AXCheckBox || click_text "$SS" "Stage Manager" AXCheckBox
# run 47440974884 (12_end.png): the click opens a "Stage Manager" sheet with [Not Now] [Turn On Stage Manager]; nothing is on until that is clicked.
sleep 2
ax dump "$SS" "$OUT/mac/${CLIP}_sheet_ax.txt" 2>/dev/null
if wait_for "Turn On Stage Manager" 15; then
  click_text "$SS" "Turn On Stage Manager" AXButton || { step "click the Turn On Stage Manager button at 1173,802"; move_click 1173 802; }
else
  step "click the Turn On Stage Manager button at 1173,802"; move_click 1173 802
fi
sleep 4
rest_pointer
sleep 3
V=$(defaults read com.apple.WindowManager GloballyEnabled 2>/dev/null)
S=$(switch_state "Stage Manager")
if [ "$V" = "1" ] || [ "$S" = "1" ]; then result PASS
else result "FAIL (Stage Manager still off; value=$V switch=$S)"; fi
sleep 4
