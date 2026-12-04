# How to make the Dock smaller on Mac
# DUR=70
open_settings
settings_page "Desktop & Dock" "Dock Size" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
BEFORE=$(defaults read com.apple.dock tilesize 2>/dev/null || echo 64)
click_text "$SS" "Dock Size" AXSlider
for i in $(seq 1 20); do press_code "Left arrow, Dock gets smaller" 123; sleep 0.3; done
rest_pointer
sleep 3
AFTER=$(defaults read com.apple.dock tilesize 2>/dev/null || echo 64)
if [ "${AFTER%.*}" -lt "${BEFORE%.*}" ] 2>/dev/null; then result "PASS (tile size $BEFORE -> $AFTER)"
else result "FAIL (Dock size unchanged: $BEFORE -> $AFTER)"; fi
sleep 4
