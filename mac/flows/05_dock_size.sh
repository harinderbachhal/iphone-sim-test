# How to make the Dock smaller on Mac
# DUR=70
open_settings
settings_page "Desktop & Dock" "Dock Size" || step "page Desktop & Dock not drawn"
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
BEFORE=$(defaults read com.apple.dock tilesize 2>/dev/null || echo 64)
# run 47440974884: clicking the slider middle JUMPED it 64 -> 72 and the plain Left-arrow presses were ignored by System Events.
# So drag the knob to the left like a person. Knob x = track x + (size-16)/112 * track width (checked on the 64 screenshot: 887).
if pos=$(ax find "$SS" "Dock Size" --role AXSlider 2>>"$STEPS"); then
  read -r cx cy sx sy sw sh <<<"$pos"
  kx=$(( sx + (${BEFORE%.*} - 16) * sw / 112 )); tx=$(( sx + sw / 8 ))
  step "drag the Dock Size slider left from $kx,$cy to $tx,$cy"
  "$CLICLICK" -e 250 "m:$kx,$cy" w:300 "dd:$kx,$cy" "dm:$(( kx - 15 )),$cy" "dm:$(( (kx + tx) / 2 )),$cy" "dm:$tx,$cy" w:300 "du:$tx,$cy"
else
  step "MISS Dock Size slider"
fi
rest_pointer
sleep 3
AFTER=$(defaults read com.apple.dock tilesize 2>/dev/null || echo 64)
if [ "${AFTER%.*}" -lt "${BEFORE%.*}" ] 2>/dev/null; then result "PASS (tile size $BEFORE -> $AFTER)"
else result "FAIL (Dock size not smaller: $BEFORE -> $AFTER)"; fi
sleep 4
