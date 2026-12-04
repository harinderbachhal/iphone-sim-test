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


# ---- batch-1 helpers (flows 04+) -------------------------------------------------------------------------------
rest_pointer() { [ -n "$CLICLICK" ] && "$CLICLICK" -e 250 m:1500,620; }   # run 7: a pointer resting on a control pops a tooltip

# wait_for TEXT [SECS] - wait until TEXT is on screen in System Settings (panes draw late on the runner)
wait_for() { local i n=$(( ${2:-30} / 3 )); for i in $(seq 1 "$n"); do ax find "$SS" "$1" >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }

# settings_page PAGE PROBE - click the sidebar page, wait for a control called PROBE; if the pane stays stale, go via General once
settings_page() {
  click_text "$SS" "$1" || return 1
  wait_for "$2" 30 && return 0
  step "page '$1' did not draw -> re-open via General"
  click_text "$SS" "General"; sleep 3; click_text "$SS" "$1"
  wait_for "$2" 45
}

# switch_state LABEL - 1 / 0 of the switch on the row of LABEL (read from the real control)
switch_state() { ax val "$SS" "$1" AXCheckBox 2>/dev/null; }

# press_code DESCRIPTION KEYCODE [command|shift|option|control ...] - a real key press (System Events)
press_code() {
  local desc=$1 code=$2 mods="" m; shift 2
  for m in "$@"; do mods="$mods${mods:+, }$m down"; done
  step "press $desc"
  osascript -e "with timeout of 8 seconds" -e "tell application \"System Events\" to key code $code${mods:+ using {$mods}}" -e "end timeout" >/dev/null 2>&1
}
type_text() { step "type '$1'"; osascript -e "with timeout of 8 seconds" -e "tell application \"System Events\" to keystroke \"$1\"" -e "end timeout" >/dev/null 2>&1; }

# ---- FIX1 helpers (run 47440974884) ------------------------------------------------------------------------------
# Run 47440974884: a plain key code with NO modifier (Left arrow 123, Return 36, Esc 53) sent by System Events did nothing on the
# runner (05 slider never moved, 27/28 Return never pressed, 26 Esc never closed the window), while key code WITH Command/Shift
# and `keystroke "text"` worked. cliclick posts a real HID key press, so plain keys go through it.
# press_key DESCRIPTION NAME  (NAME = cliclick key name: return, esc, arrow-left, arrow-down, tab, end ...)
press_key() {
  local desc=$1 name=$2 code
  step "press $desc"
  if [ -n "$CLICLICK" ]; then "$CLICLICK" -w 80 "kp:$name" >/dev/null 2>&1 && return 0; fi
  case "$name" in return) code=36;; esc) code=53;; arrow-left) code=123;; arrow-right) code=124;; arrow-down) code=125;; arrow-up) code=126;; tab) code=48;; end) code=119;; *) return 1;; esac
  osascript -e "with timeout of 8 seconds" -e "tell application \"System Events\" to key code $code" -e "end timeout" >/dev/null 2>&1
}

# fq_bounds - "x y w h" of the Force Quit Applications window (on screen), empty if none. Owner is loginwindow, so match by size too.
fq_bounds() {
  "$PY" -c '
try:
    from Quartz import CGWindowListCopyWindowInfo, kCGWindowListOptionOnScreenOnly, kCGNullWindowID
except Exception:
    raise SystemExit(1)
for w in CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID) or []:
    b = w.get("kCGWindowBounds") or {}
    o = w.get("kCGWindowOwnerName") or ""; n = w.get("kCGWindowName") or ""
    if "Force Quit" in n or "Force Quit" in o or (o == "loginwindow" and 250 < b.get("Width", 0) < 700 and 200 < b.get("Height", 0) < 600 and w.get("kCGWindowLayer", 0) == 0):
        print(int(b["X"]), int(b["Y"]), int(b["Width"]), int(b["Height"])); break
' 2>/dev/null
}
force_quit_open() {
  [ -n "$(fq_bounds)" ] && return 0
  osascript -e 'tell application "System Events" to get name of every window of every process' 2>/dev/null | grep -q "Force Quit Applications"
}
# close the Force Quit window by clicking its red close button (it stayed open through clips 27/28 in run 47440974884)
close_force_quit() {
  local b x y; b=$(fq_bounds); [ -z "$b" ] && return 0
  read -r x y _ <<<"$b"; step "click the red close button of Force Quit at $((x + 16)),$((y + 16))"
  move_click "$((x + 16))" "$((y + 16))"; sleep 1
}

# scroll_pane [N] - mouse-wheel scroll down in the System Settings page (cliclick has no scroll); pointer is parked over the page first
scroll_pane() {
  [ -n "$CLICLICK" ] && "$CLICLICK" -e 200 m:1020,560 >/dev/null 2>&1
  "$PY" -c '
import sys, time
from Quartz import CGEventCreateScrollWheelEvent, CGEventPost, kCGHIDEventTap, kCGScrollEventUnitLine
for _ in range(int(sys.argv[1])):
    CGEventPost(kCGHIDEventTap, CGEventCreateScrollWheelEvent(None, kCGScrollEventUnitLine, 1, -4)); time.sleep(0.15)
' "${1:-5}" 2>/dev/null
  sleep 1
}

# open_finder [FOLDER] - click Finder in the Dock like a person, then show FOLDER (default ~/Documents) in a normal window
# (no AppleScript to "Finder": that would ask for Automation permission; `open` + System Events only need Accessibility)
open_finder() {
  local folder=${1:-$HOME/Documents} pos cx cy
  if pos=$(ax find Dock "Finder" --role AXDockItem 2>>"$STEPS"); then
    read -r cx cy _ <<<"$pos"; step "click Finder in the Dock at $cx,$cy"; move_click "$cx" "$cy"
  else
    step "no Finder Dock icon -> open"; open -a Finder
  fi
  sleep 3
  mkdir -p "$folder"; open "$folder"; sleep 3
  osascript -e 'with timeout of 10 seconds' -e 'tell application "System Events" to tell process "Finder"' \
    -e 'set size of window 1 to {1080, 660}' -e 'set position of window 1 to {420, 160}' -e 'end tell' -e 'end timeout' >/dev/null 2>&1
  sleep 2
}
close_finder_windows() {
  osascript -e 'with timeout of 10 seconds' -e 'tell application "System Events" to tell process "Finder"' \
    -e 'repeat while (count of windows) > 0' -e 'click (button 1 of window 1)' -e 'delay 0.5' -e 'end repeat' -e 'end tell' -e 'end timeout' >/dev/null 2>&1
}

# reset_pref DOMAIN KEY WANT PROC - WANT = value that means "clean" (key absent counts as WANT=absent); deletes/writes only on a difference
RESET_RESTART=""
reset_del() {   # reset_del DOMAIN KEY PROC : remove the key if it exists, restart PROC later
  if defaults read "$1" "$2" >/dev/null 2>&1; then defaults delete "$1" "$2" 2>/dev/null; RESET_RESTART="$RESET_RESTART $3"; fi
}
reset_set() {   # reset_set DOMAIN KEY TYPE VALUE PROC : write VALUE if the key reads differently
  local cur; cur=$(defaults read "$1" "$2" 2>/dev/null || echo absent)
  case "$cur" in "$4") return;; true) [ "$4" = 1 ] && return;; false) [ "$4" = 0 ] && return;; esac
  defaults write "$1" "$2" "-$3" "$4"; RESET_RESTART="$RESET_RESTART $5"
}

# every setting any flow changes goes back here (table in DONE_MAC_FLOWS_B1.md)
reset_everything() {
  RESET_RESTART=""
  # Dock (04 autohide, 05 size, 06 launch animation, 07 recents, 11 position)
  reset_del com.apple.dock autohide Dock
  reset_del com.apple.dock tilesize Dock
  reset_del com.apple.dock launchanim Dock
  reset_set com.apple.dock show-recents bool 0 Dock          # baseline set by prepare.sh
  reset_set com.apple.dock orientation string bottom Dock
  # 12 Stage Manager
  reset_set com.apple.WindowManager GloballyEnabled bool 0 "Dock WindowManager"
  # 08 accent colour, 09/10 scroll bars, 16 24-hour clock, 13/14 sounds, 17 keyboard navigation
  reset_del -g AppleAccentColor ""; reset_del -g AppleHighlightColor ""
  reset_del -g AppleShowScrollBars ""; reset_del -g AppleScrollerPagingBehavior ""
  reset_del -g AppleICUForce24HourTime ""
  reset_del com.apple.systemsound com.apple.sound.uiaudio.enabled ""
  reset_set -g com.apple.sound.beep.feedback int 0 ""
  reset_del -g AppleKeyboardUIMode ""
  # 20/21/22 Finder hidden files, path bar, status bar
  reset_del com.apple.finder AppleShowAllFiles Finder
  reset_del com.apple.finder ShowPathbar Finder
  reset_del com.apple.finder ShowStatusBar Finder
  for p in $(echo "$RESET_RESTART" | tr ' ' '\n' | sort -u); do
    case "$p" in
      Dock) killall Dock 2>/dev/null; sleep 2;;
      WindowManager) killall WindowManager 2>/dev/null; sleep 1;;
      Finder) killall Finder 2>/dev/null; sleep 3;;
    esac
  done
  # 15 mute
  osascript -e 'set volume without output muted' >/dev/null 2>&1
  # 23/24/25 screenshots + recordings, 27 new folder, 26/28 windows and apps left open
  rm -f "$HOME"/Desktop/Screenshot*.png "$HOME"/Desktop/Screen\ Recording*.mov 2>/dev/null
  rmdir "$HOME/Documents/My Folder" "$HOME/Documents/untitled folder" 2>/dev/null
  close_finder_windows
  pkill -x Calculator 2>/dev/null
  close_force_quit
  press_key "Escape" esc   # Esc closes Spotlight / screenshot bar (plain key via cliclick; System Events ignored it in run 47440974884)
}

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
  reset_everything
  dismiss_popups
  local sw sh; read -r sw sh <<<"$(screen_size)"
  [ -n "$CLICLICK" ] && "$CLICLICK" "m:$(( sw / 2 )),$(( sh / 2 ))"
  sleep 2
}
