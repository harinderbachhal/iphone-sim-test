# How to make a new folder on Mac
# DUR=55
open_finder
press_code "Shift-Command-N, new folder" 45 command shift
sleep 2
type_text "My Folder"
press_key "Return, keep the name" return   # run 47440974884: Return as a plain System Events key code was ignored (name stayed in edit mode)
rest_pointer
sleep 3
if [ -d "$HOME/Documents/My Folder" ]; then result PASS; else result "FAIL (folder not created: $(ls "$HOME/Documents" | head -3 | tr '\n' ' '))"; fi
sleep 4
