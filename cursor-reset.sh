#!/bin/sh
# Clear a stale hardware cursor ("ghost" second mouse cursor).
#
# Hybrid Intel+NVIDIA: the external monitors hang off the NVIDIA GPU. Hyprland
# sometimes leaves a cursor image on the NVIDIA hardware cursor plane at startup
# (or after the monitors turn off and on), then draws its own software cursor
# (cursor:no_hardware_cursors = true), so the old image stays frozen on screen.
# Hyprland only clears that plane when the option *changes*, so flip it there
# and back to the configured value.
#
# Usage: cursor-reset.sh [delay-seconds...]   e.g. "cursor-reset.sh 1 3 6"
# runs the reset after each delay (counted from the start).

# Hyprland 0.55+ takes Lua via "hyprctl eval"; older versions use keyword/dispatch.
if [ "$(hyprctl eval 'return 1' 2>/dev/null)" = ok ]; then lua=1; else lua=; fi

set_hw_cursors() {
    if [ -n "$lua" ]; then hyprctl eval "hl.config({ cursor = { no_hardware_cursors = $1 } })" >/dev/null
    else hyprctl keyword cursor:no_hardware_cursors "$1" >/dev/null; fi
}
move_cursor() {  # x y
    if [ -n "$lua" ]; then hyprctl eval "hl.dispatch(hl.dsp.cursor.move({ x = $1, y = $2 }))" >/dev/null
    else hyprctl dispatch movecursor "$1" "$2" >/dev/null; fi
}

reset() {
    val=$(hyprctl getoption cursor:no_hardware_cursors -j | sed -n 's/.*"int": *\([0-9]*\).*/\1/p')
    [ -n "$val" ] || val=1
    if [ "$val" = 0 ]; then tmp=1; else tmp=0; fi
    pos=$(hyprctl cursorpos | tr -d ' ' | tr ',' ' ')   # "x y"
    # Separate calls with a pause and a cursor update in between, so Hyprland
    # really sees the intermediate value (a single --batch might not).
    set_hw_cursors "$tmp"
    [ -n "$pos" ] && move_cursor $pos
    sleep 0.3
    set_hw_cursors "$val"
}

[ $# -eq 0 ] && set -- 0
elapsed=0
for t in "$@"; do
    [ "$t" -gt "$elapsed" ] && sleep $((t - elapsed)) && elapsed=$t
    reset
done
