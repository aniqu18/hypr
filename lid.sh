#!/bin/sh
# Turn the laptop screen (eDP-1) off when the lid is closed, on when open.
#
# The rule is written to lid-monitor.conf, which hyprland.conf sources, so a
# config reload already has the right setting (otherwise every reload would
# briefly re-enable the closed screen, which breaks waybar/hyprpaper).
#
# Called on startup/reload (exec) and by the lid switch binds in hyprland.conf.

conf="$HOME/.config/hypr/lid-monitor.conf"

if grep -q closed /proc/acpi/button/lid/*/state 2>/dev/null; then
    rule="eDP-1, disable"
else
    rule="eDP-1, preferred, auto, auto"
fi

# Already in effect (e.g. after a reload): nothing to do.
[ "$(cat "$conf" 2>/dev/null)" = "monitor = $rule" ] && exit 0

echo "monitor = $rule" > "$conf"
hyprctl keyword monitor "$rule"
~/.config/hypr/cursor-reset.sh 1 &   # monitor change can leave a ghost cursor

case "$rule" in
    *disable) ;;
    *) sleep 0.5 && ~/.config/hypr/ws.sh sync ;;   # give the laptop screen the matching workspace
esac
