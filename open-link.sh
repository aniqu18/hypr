#!/bin/sh
# Default-browser wrapper: open links/HTML files in Firefox, workspace-aware.
#   Hyprland: if a Firefox window is on the current workspace (either monitor,
#             see ws.sh) -> new tab in it; otherwise -> new Firefox window here.
#   Elsewhere (GNOME etc.): Firefox's normal behaviour.
# Registered via ~/.local/share/applications/firefox-workspace.desktop

here=$(dirname "$(readlink -f "$0")")
snap_desktop=/var/lib/snapd/desktop/applications/firefox_firefox.desktop

# open_in tab|window|default URL...
# The Firefox snap can't see the real /tmp (its sandbox has a private one), so for
# the snap we go through `gio launch` with a desktop file carrying
# X-SnapInstanceName: that makes it share local files into the sandbox.
open_in() {
    mode=$1; shift
    if [ -e "$snap_desktop" ]; then
        case $mode in
            default) exec gio launch "$snap_desktop" "$@" ;;
            *)       exec gio launch "$here/firefox-$mode.desktop" "$@" ;;
        esac
    else
        case $mode in
            default) exec firefox "$@" ;;
            *)       exec firefox --new-"$mode" "$@" ;;
        esac
    fi
}

if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ] || ! command -v jq >/dev/null; then
    open_in default "$@"
fi

ws=$(hyprctl -j activeworkspace | jq -r .id)

# Most recently focused Firefox window on the same linked workspace number
addr=$(hyprctl -j clients | jq -r --argjson ws "$ws" '
    def n: (. - 1) % 10;
    [ .[] | select(.workspace.id > 0 and $ws > 0
                   and (.workspace.id | n) == ($ws | n)
                   and (.class | test("^(firefox|firefox_firefox|org\\.mozilla\\.firefox)$"))) ]
    | sort_by(.focusHistoryID) | .[0].address // empty')

if [ -n "$addr" ]; then
    if [ "$(hyprctl eval 'return 1' 2>/dev/null)" = ok ]; then   # Hyprland 0.55+
        hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:$addr\" }))" >/dev/null
    else
        hyprctl dispatch focuswindow "address:$addr" >/dev/null
    fi
    sleep 0.15   # let Firefox notice which of its windows is now focused
    open_in tab "$@"
else
    open_in window "$@"
fi
