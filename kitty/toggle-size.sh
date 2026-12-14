#!/usr/bin/env bash
# Toggle the focused kitty window between dropdown height (40%) and full screen.
# Bound to F11 in kitty.conf. tdrop resets the dropdown to 40% on every F12 show.

wid=$(xdotool getactivewindow) || exit 1
read -r sw sh < <(xdotool getdisplaygeometry)

# Non-dropdown kitty windows: use the window manager's normal fullscreen.
if [[ "$(xprop -id "$wid" WM_CLASS)" != *'"dropdown"'* ]]; then
  wmctrl -i -r "$wid" -b toggle,fullscreen
  exit 0
fi

# Grow to the work area (screen minus panel), not the full screen: an undecorated
# window exactly the size of the screen is treated as fullscreen by Cinnamon,
# which then refuses to shrink it back.
read -r _ _ _ wa_h _ < <(xprop -root _NET_WORKAREA | tr -d ',' | cut -d= -f2)
eval "$(xdotool getwindowgeometry --shell "$wid")"   # sets WIDTH HEIGHT X Y

if (( HEIGHT >= wa_h * 9 / 10 )); then
  xdotool windowsize "$wid" "$sw" $(( sh * 40 / 100 ))
else
  xdotool windowmove "$wid" 0 0 windowsize "$wid" "$sw" "$wa_h"
fi
