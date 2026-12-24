#!/bin/bash
# space-focus.sh <index|next|prev|first|last> [display]
#
# Workaround for: `yabai -m space --focus N` silently does nothing (exit 0,
# no error) on this macOS/yabai build. Window focus and `window --space` still
# work, and macOS' own Mission Control shortcuts still work, so we use those.
#
# Strategy:
#   1. If the target space has a window, focus that window (instant, no anim).
#   2. Otherwise step over with the native ctrl+left / ctrl+right shortcut.
#
# Remove this script from skhdrc once yabai's `space --focus` is fixed.

set -u

target="${1:-}"

spaces=$(yabai -m query --spaces 2>/dev/null)
[[ -z "$spaces" ]] && exit 1
count=$(jq 'length' <<<"$spaces")
(( count < 1 )) && exit 1

cur=$(yabai -m query --spaces --space 2>/dev/null | jq -r '.index')
[[ -z "$cur" || "$cur" == "null" ]] && exit 1

case "$target" in
  next)  target=$(( cur % count + 1 )) ;;
  prev)  target=$(( (cur - 2 + count) % count + 1 )) ;;
  first) target=1 ;;
  last)  target=$count ;;
  ''|*[!0-9]*) exit 1 ;;
esac

(( target > count )) && exit 1
[[ "$target" == "$cur" ]] && exit 0

spot() { yabai -m query --spaces --space 2>/dev/null | jq -r '.index'; }

focus_window_on() {
  local t=$1 wid
  wid=$(yabai -m query --windows 2>/dev/null | jq -r --argjson t "$t" '
    [ .[] | select(.space == $t)
          | select((.["is-minimized"] // false) | not)
          | select((.["is-hidden"] // false) | not) ]
    | if length > 0 then .[0].id else empty end')
  [[ -z "$wid" ]] && return 1
  yabai -m window --focus "$wid" >/dev/null 2>&1 || return 1
  for _ in 1 2 3 4 5 6; do
    sleep 0.1
    [[ "$(spot)" == "$t" ]] && return 0
  done
  return 1
}

focus_window_on "$target" && exit 0

delta=$(( target - cur ))
step=right
(( delta < 0 )) && step=left

for (( i = 0; i < ${delta#-}; i++ )); do
  skhd -k "ctrl - $step"
  for _ in 1 2 3 4 5 6; do
    sleep 0.12
    [[ "$(spot)" == "$target" ]] && break
  done
done

exit 0
