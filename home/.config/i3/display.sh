#!/bin/bash
#
# Fit the desktop to the connected screens. Works on any machine.
#   One screen:        use it at its preferred resolution.
#   Laptop + monitor:  the monitor is primary and the laptop screen sits below
#                      it, or is switched off while the lid is closed.

set -euo pipefail

panel=''
monitors=()
args=()

while read -r name state; do
  if [[ $state == disconnected ]]; then
    args+=(--output "$name" --off)
  elif [[ $name == @(eDP|LVDS|DSI)* ]]; then
    panel=$name
  else
    monitors+=("$name")
  fi
done < <(xrandr --query | awk '$2 ~ /^(dis)?connected$/ { print $1, $2 }')

for i in "${!monitors[@]}"; do
  args+=(--output "${monitors[i]}" --auto)
  if ((i == 0)); then
    args+=(--primary)
  else
    args+=(--right-of "${monitors[i - 1]}")
  fi
done

if [[ -n $panel ]]; then
  if ((${#monitors[@]} == 0)); then
    args+=(--output "$panel" --auto --primary)
  elif grep -qs closed /proc/acpi/button/lid/*/state; then
    args+=(--output "$panel" --off)
  else
    args+=(--output "$panel" --auto --below "${monitors[0]}")
  fi
fi

xrandr "${args[@]}"
