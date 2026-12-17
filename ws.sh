#!/bin/sh
# Linked workspaces across monitors: "workspace N" = workspace N on every monitor.
#
# Each monitor gets its own block of 10 Hyprland workspace IDs:
#   external monitors, left to right: 1-10, 11-20, 21-30, ...
#   laptop screen (eDP*):             51-60
# The bar shows them all as 1-10.
#
# Usage: ws.sh go N     switch every monitor to workspace N
#        ws.sh move N   send the focused window to workspace N (on its monitor), then switch
#        ws.sh next | prev
#        ws.sh sync     put every monitor on the focused monitor's workspace number

mons=$(hyprctl -j monitors) || exit 1

# lines of "<name> <offset>"
layout=$(printf '%s' "$mons" | jq -r '
  ([.[] | select(.name | startswith("eDP") | not)] | sort_by(.x) | to_entries
     | map("\(.value.name) \(.key * 10)")) +
  ([.[] | select(.name | startswith("eDP"))] | map("\(.name) 50"))
  | .[]')

focused=$(printf '%s' "$mons" | jq -r '.[] | select(.focused) | .name')
cur_id=$(printf '%s' "$mons" | jq -r '.[] | select(.focused) | .activeWorkspace.id')
offset_of() { printf '%s\n' "$layout" | awk -v m="$1" '$1 == m { print $2 }'; }

cur_n=$(( (cur_id - 1) % 10 + 1 ))
[ "$cur_id" -gt 0 ] 2>/dev/null || cur_n=1   # special workspaces have negative IDs

case "$1" in
  go)   n=$2 ;;
  move) n=$2 ;;
  sync) n=$cur_n ;;
  next) n=$(( cur_n % 10 + 1 )) ;;
  prev) n=$(( (cur_n + 8) % 10 + 1 )) ;;
  *)    echo "usage: $0 go|move N | next | prev | sync" >&2; exit 2 ;;
esac
case "$n" in ''|*[!0-9]*) exit 2 ;; esac
[ "$n" -ge 1 ] && [ "$n" -le 10 ] || exit 2

others=$(printf '%s\n' "$layout" | awk -v f="$focused" '$1 != f { print $1 }')
target() { echo $(( $(offset_of "$1") + n )); }

# Switch the other monitors first, the focused one last, so focus stays where it was.
# no_warps: don't let the monitor hops move the mouse.
if [ "$(hyprctl eval 'return 1' 2>/dev/null)" = ok ]; then
  # Hyprland 0.55+: dispatchers are Lua; run every step in one eval.
  lua='hl.config({ cursor = { no_warps = true } })'
  if [ "$1" = move ]; then
    lua="$lua; hl.dispatch(hl.dsp.window.move({ workspace = $(target "$focused"), follow = false }))"
  fi
  for m in $others "$focused"; do
    lua="$lua; hl.dispatch(hl.dsp.focus({ monitor = \"$m\" })); hl.dispatch(hl.dsp.focus({ workspace = $(target "$m") }))"
  done
  hyprctl eval "$lua; hl.config({ cursor = { no_warps = false } })" >/dev/null
else
  # Hyprland <= 0.54
  batch="keyword cursor:no_warps true"
  if [ "$1" = move ]; then
    batch="$batch ; dispatch movetoworkspacesilent $(target "$focused")"
  fi
  for m in $others "$focused"; do
    batch="$batch ; dispatch focusmonitor $m ; dispatch workspace $(target "$m")"
  done
  hyprctl --batch "$batch ; keyword cursor:no_warps false" >/dev/null
fi
