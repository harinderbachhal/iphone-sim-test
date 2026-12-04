# How to open an app with Spotlight on Mac
# DUR=55
press_code "Command-Space, Spotlight" 49 command
sleep 3
type_text "Calculator"
sleep 4
press_code "Return, open the top result" 36
for i in $(seq 1 15); do pgrep -xq Calculator && break; sleep 1; done
sleep 3
if pgrep -xq Calculator; then result PASS; else result "FAIL (Calculator did not open)"; fi
sleep 4
