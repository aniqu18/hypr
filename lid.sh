#!/bin/sh
# Turn the laptop screen (eDP-1) off when the lid is closed, on when open.
# Called on startup/reload (exec) and by the lid switch binds in hyprland.conf.
if grep -q closed /proc/acpi/button/lid/*/state 2>/dev/null; then
    hyprctl keyword monitor "eDP-1, disable"
else
    hyprctl keyword monitor "eDP-1, preferred, auto, auto"
fi
