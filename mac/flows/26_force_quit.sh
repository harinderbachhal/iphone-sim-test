# How to open Force Quit on Mac
# DUR=45
press_code "Option-Command-Escape, Force Quit window" 53 command option
for i in $(seq 1 8); do force_quit_open && break; sleep 1; done
sleep 3
# run 47440974884: the window DID open (26_end.png) but the old System Events window-name check never saw it. Checked by window list now.
if force_quit_open; then result PASS
else result "FAIL (Force Quit window not shown)"; fi
sleep 4
# Esc never closed it (it also stayed open through clips 27 and 28): click its red close button
step "close the Force Quit window with its red button"
fb=$(fq_bounds)
if [ -n "$fb" ]; then close_force_quit; else move_click 231 696; fi   # fallback: red button where the window opened in the 1920x1080 screenshot
sleep 2
