#!/bin/bash
# Topic-bank survey: open every System Settings page this Mac has, screenshot it and save its accessibility tree,
# so the next tutorial scripts are written from real names and positions. Not recorded as video.
OUT=${1:-out/mac_survey}; mkdir -p "$OUT"
REPO=$(cd "$(dirname "$0")/.." && pwd); export REPO
STEPS="$OUT/survey.txt"; RESULTS="$OUT/survey.txt"; CLIP=survey
source "$REPO/mac/lib.sh"
mac_reset
open_settings
ax dump "$SS" "$OUT/00_start_ax.txt"
screencapture -x "$OUT/00_start.png"
PAGES=("Wi-Fi" "Bluetooth" "Network" "Battery" "Energy" "General" "Accessibility" "Appearance" "Apple Intelligence & Siri" "Siri"
  "Control Center" "Desktop & Dock" "Displays" "Spotlight" "Wallpaper" "Notifications" "Sound" "Focus" "Screen Time"
  "Lock Screen" "Privacy & Security" "Login Password" "Touch ID & Password" "Users & Groups" "Internet Accounts" "Passwords"
  "Game Center" "Wallet & Apple Pay" "Keyboard" "Mouse" "Trackpad" "Printers & Scanners" "Screen Saver")
GENERAL=("About" "Software Update" "Storage" "AirDrop & Handoff" "AutoFill & Passwords" "Date & Time" "Language & Region"
  "Login Items & Extensions" "Sharing" "Startup Disk" "Time Machine" "Device Management" "Transfer or Reset")
i=0
for p in "${PAGES[@]}"; do
  i=$((i + 1)); f=$(printf "%02d_%s" "$i" "${p//[^A-Za-z0-9]/_}")
  if click_text "$SS" "$p"; then
    sleep 2; screencapture -x "$OUT/$f.png"; ax dump "$SS" "$OUT/${f}_ax.txt"; echo "OPEN $p" >> "$OUT/pages.txt"
    if [ "$p" = "General" ]; then
      for g in "${GENERAL[@]}"; do
        if click_text "$SS" "$g"; then
          sleep 2; gf="${f}__${g//[^A-Za-z0-9]/_}"
          screencapture -x "$OUT/$gf.png"; ax dump "$SS" "$OUT/${gf}_ax.txt"; echo "OPEN General > $g" >> "$OUT/pages.txt"
          osascript -e 'tell application "System Events" to keystroke "[" using command down' >/dev/null 2>&1; sleep 2
        else echo "MISSING General > $g" >> "$OUT/pages.txt"; fi
      done
    fi
  else
    echo "MISSING $p" >> "$OUT/pages.txt"
  fi
done
mac_reset
