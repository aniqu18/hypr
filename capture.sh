#!/usr/bin/env bash
# Screenshot / screen-recording menu (bound to Print).
# Needs: wofi, grim, slurp, wl-copy, wf-recorder, jq, notify-send
# Press Print again while recording to get a "Stop recording" entry.

PICS="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")"
VIDS="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Videos")"
STATE="${XDG_RUNTIME_DIR:-/tmp}/capture-recording"   # holds path of the current recording
stamp() { date +%F_%H-%M-%S; }

focused_output() {
    hyprctl monitors -j | jq -r '.[] | select(.focused) | .name'
}

# Default sink's monitor source = "what you hear" (not the microphone)
desktop_audio() {
    local sink
    sink="$(wpctl inspect @DEFAULT_AUDIO_SINK@ 2>/dev/null | sed -n 's/.*node\.name = "\(.*\)"/\1/p' | head -n1)"
    [ -n "$sink" ] && echo "$sink.monitor"
}

stop_recording() {
    pkill -INT -x wf-recorder
    # wait for the file to be finalized
    for _ in $(seq 50); do pgrep -x wf-recorder >/dev/null || break; sleep 0.1; done
    local file
    file="$(cat "$STATE" 2>/dev/null)"
    rm -f "$STATE"
    notify-send -i media-record "Recording saved" "${file:-$VIDS}"
}

start_recording() {   # $1 = area|screen, $2 = audio (optional)
    if ! command -v wf-recorder >/dev/null; then
        notify-send -u critical "wf-recorder not installed" "sudo apt install wf-recorder"
        exit 1
    fi
    local args=() geom file
    if [ "$1" = area ]; then
        geom="$(slurp)" || exit 0          # Esc cancels
        args+=(-g "$geom")
    else
        args+=(-o "$(focused_output)")
    fi
    if [ "$2" = audio ]; then
        local src; src="$(desktop_audio)"
        args+=("--audio${src:+=$src}")
    fi
    mkdir -p "$VIDS"
    file="$VIDS/recording-$(stamp).mp4"
    echo "$file" > "$STATE"
    notify-send -t 2000 -i media-record "Recording started" "Press Print to stop"
    wf-recorder "${args[@]}" -f "$file" >/dev/null 2>&1 &
    disown
}

if pgrep -x wf-recorder >/dev/null; then
    opts="⏹  Stop recording"
else
    opts="  Screenshot area (clipboard)
  Screenshot screen
  Record area
  Record screen
  Record area + audio
  Record screen + audio"
fi

choice="$(printf '%s\n' "$opts" | wofi --dmenu --insensitive --prompt Capture --lines 7)" || exit 0

case "$choice" in
    *"Stop recording")
        stop_recording ;;
    *"Screenshot area"*)
        geom="$(slurp)" || exit 0
        grim -g "$geom" - | wl-copy && notify-send -t 2000 -i camera-photo "Screenshot copied to clipboard" ;;
    *"Screenshot screen")
        mkdir -p "$PICS"
        f="$PICS/screenshot-$(stamp).png"
        sleep 0.2   # let wofi close so it isn't in the shot
        grim -o "$(focused_output)" "$f" && wl-copy < "$f" && notify-send -t 3000 -i camera-photo "Screenshot saved" "$f" ;;
    *"Record area + audio")   start_recording area audio ;;
    *"Record screen + audio") start_recording screen audio ;;
    *"Record area")           start_recording area ;;
    *"Record screen")         start_recording screen ;;
esac
