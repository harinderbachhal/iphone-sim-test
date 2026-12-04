# How to check your Mac's chip, memory and macOS version
# DUR=60
open_settings
settings_page "General" "About" || step "General not drawn"
click_text "$SS" "About" AXButton
wait_for "Serial number" 40
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
rest_pointer
sleep 4
if ax find "$SS" "Serial number" >/dev/null 2>&1 && ax find "$SS" "Memory" >/dev/null 2>&1; then result "PASS ($(sw_vers -productVersion), $(sysctl -n hw.memsize | awk '{print $1/1073741824}') GB)"
else result "FAIL (About page not shown)"; fi
sleep 4
