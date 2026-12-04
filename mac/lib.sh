# Shared helpers for Mac tutorial scripts (sourced by record_all.sh / survey.sh / flows).
# A flow only says WHAT a person does ("click Appearance", "click Dark"); these helpers find the thing on screen
# by its accessibility text and move the mouse there smoothly, so the recording looks like a person doing it.
REPO=${REPO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}
PY=${PY:-$HOME/axenv/bin/python}
AXPY="$REPO/mac/ax.py"
SS="System Settings"
CLICLICK=$(command -v cliclick || true)
STEPS=${STEPS:-/dev/null}
T0=${T0:-$(date +%s)}

ax() { perl -e 'alarm shift; exec @ARGV' 40 "$PY" "$AXPY" "$@"; }   # never hang a clip
step() { echo "$(( $(date +%s) - T0 ))s $*" >> "$STEPS"; }
result() { echo "$CLIP $*" | tee -a "$RESULTS"; }

# move the pointer like a hand (eased), short pause, click
move_click() {
  if [ -n "$CLICLICK" ]; then "$CLICLICK" -e 250 "m:$1,$2" w:250 "c:$1,$2"; else return 1; fi
}

# click_text APP TEXT [ROLE]  - find by accessibility text and click it; falls back to AXPress (no visible mouse)
click_text() {
  local app=$1 text=$2 role=${3:-} pos cx cy
  if pos=$(ax find "$app" "$text" ${role:+--role "$role"} 2>>"$STEPS"); then
    read -r cx cy _ <<<"$pos"
    step "click '$text' at $cx,$cy"
    move_click "$cx" "$cy" || { step "no cliclick -> AXPress '$text'"; ax press "$app" "$text" ${role:+--role "$role"} >/dev/null 2>&1; }
    sleep 1.5
    return 0
  fi
  step "MISS '$text' ${role}"
  return 1
}

# click_near APP LABEL ROLE  - the control (pop-up, switch) on the same row as its label
click_near() {
  local pos cx cy
  if pos=$(ax near "$1" "$2" "$3" 2>>"$STEPS"); then
    read -r cx cy _ <<<"$pos"; step "click $3 next to '$2' at $cx,$cy"; move_click "$cx" "$cy"; sleep 1.5; return 0
  fi
  step "MISS $3 near '$2'"; return 1
}

screen_size() { "$PY" -c 'from AppKit import NSScreen; f=NSScreen.mainScreen().frame(); print(int(f.size.width), int(f.size.height))'; }

# open System Settings like a person (click its Dock icon), wait for the real window, centre it
# (run 3: `open -a` started the app with NO window, and osascript on the missing window hung 2 minutes)
open_settings() {
  local pos cx cy
  if pos=$(ax find Dock "System Settings" --role AXDockItem 2>>"$STEPS"); then
    read -r cx cy _ <<<"$pos"; step "click System Settings in the Dock at $cx,$cy"; move_click "$cx" "$cy"
  else
    step "no Dock icon found -> open"; open -b com.apple.systempreferences
  fi
  if ! ax wait-window "$SS" 20 >/dev/null; then
    step "no window yet -> open settings URL"; open "x-apple.systempreferences:"
    ax wait-window "$SS" 25 >/dev/null || { step "NO System Settings window"; return 1; }
  fi
  local sw sh; read -r sw sh <<<"$(screen_size)"
  local wh=$(( sh - 140 )); [ "$wh" -gt 900 ] && wh=900
  osascript -e "with timeout of 8 seconds" -e "tell application \"System Events\" to tell process \"System Settings\" to set size of window 1 to {820, $wh}" -e "end timeout" >/dev/null 2>&1
  osascript -e "with timeout of 8 seconds" -e "tell application \"System Events\" to tell process \"System Settings\" to set position of window 1 to {$(( (sw - 820) / 2 )), 70}" -e "end timeout" >/dev/null 2>&1
  sleep 1; step "System Settings window: $(ax wait-window "$SS" 3) (screen ${sw}x${sh})"
}

dismiss_popups() {
  ax press-any "Don't Allow" "Don’t Allow" "Not Now" "Later" "OK" >>"$STEPS" 2>&1 || true
}

base_wallpaper() { ls /System/Library/Desktop\ Pictures/*.heic 2>/dev/null | head -1; }
current_wallpaper() { osascript -e 'tell application "System Events" to get picture of current desktop' 2>/dev/null; }

# put the Mac back to the same starting look before every clip (not recorded)
mac_reset() {
  # run 4: a fresh System Settings window takes 60 s+ on the runner, so it is never quit: back to General, then hidden.
  # The clip then "opens" it from the Dock, which un-hides it at once.
  if pgrep -xq "System Settings"; then
    open "x-apple.systempreferences:com.apple.systempreferences.GeneralSettings"; sleep 3
    osascript -e 'with timeout of 8 seconds' -e 'tell application "System Events" to set visible of process "System Settings" to false' -e 'end timeout' >/dev/null 2>&1
    sleep 1
  fi
  osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to false' >/dev/null 2>&1
  local wp; wp=$(base_wallpaper)
  [ -n "$wp" ] && osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$wp\"" >/dev/null 2>&1
  if [ "$(defaults read com.apple.dock orientation 2>/dev/null)" != "bottom" ]; then
    defaults write com.apple.dock orientation bottom; killall Dock; sleep 2
  fi
  dismiss_popups
  local sw sh; read -r sw sh <<<"$(screen_size)"
  [ -n "$CLICLICK" ] && "$CLICLICK" "m:$(( sw / 2 )),$(( sh / 2 ))"
  sleep 2
}
