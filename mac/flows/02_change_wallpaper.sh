# How to change the wallpaper on Mac
# DUR=60
BEFORE=$(current_wallpaper)
open_settings
click_text "$SS" "Wallpaper" || open "x-apple.systempreferences:com.apple.Wallpaper-Settings.extension"
sleep 3
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
CUR=$(basename "$BEFORE" .heic)
DONE=""
# wallpaper thumbnails are usually labelled with the picture's name: try the Mac's own pictures, never the current one
for p in /System/Library/Desktop\ Pictures/*.heic; do
  n=$(basename "$p" .heic); [ "$n" = "$CUR" ] && continue
  if click_text "$SS" "$n" AXButton || click_text "$SS" "$n" AXImage; then DONE=$n; break; fi
done
sleep 4
if [ "$(current_wallpaper)" = "$BEFORE" ]; then   # plan B: first swatch under the "Colors" heading
  if pos=$(ax find "$SS" "Colors" 2>/dev/null); then
    read -r cx cy x y w h <<<"$pos"; step "plan B: first colour swatch under Colors"
    move_click $(( x + 45 )) $(( y + h + 40 )); sleep 4
  fi
fi
if [ "$(current_wallpaper)" != "$BEFORE" ]; then result "PASS ($DONE -> $(current_wallpaper))"; else result "FAIL (wallpaper unchanged)"; fi
sleep 4
