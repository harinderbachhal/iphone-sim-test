# How to check storage space on Mac
# DUR=60
open_settings
settings_page "General" "Storage" || step "General not drawn"
click_text "$SS" "Storage" AXButton
wait_for "Recommendations" 40
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
rest_pointer
sleep 4
if ax find "$SS" "Recommendations" >/dev/null 2>&1 && ax find "$SS" "Macintosh HD" >/dev/null 2>&1; then result "PASS ($(df -h / | awk 'NR==2{print $4}') free)"
else result "FAIL (Storage page not shown)"; fi
sleep 4
