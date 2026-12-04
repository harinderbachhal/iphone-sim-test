# How to change the wallpaper on Mac
# DUR=60
BEFORE=$(current_wallpaper)
open_settings
click_text "$SS" "Wallpaper" || open "x-apple.systempreferences:com.apple.Wallpaper-Settings.extension"
sleep 3
ax dump "$SS" "$OUT/mac/${CLIP}_ax.txt" 2>/dev/null
# thumbnails are AXButtons named after the picture (run 4 dump); these are on the Mac already (no "isRemote" download)
DONE=""
for n in "Sonoma" "Sequoia" "Macintosh" "Tahoe Day"; do
  if click_text "$SS" "$n" AXButton; then DONE=$n; break; fi
done
sleep 5
if [ "$(current_wallpaper)" != "$BEFORE" ]; then result "PASS ($DONE -> $(current_wallpaper))"; else result "FAIL (wallpaper unchanged, clicked '$DONE')"; fi
sleep 4
