#!/bin/bash
#
# Start Polybar, replacing any running copy. i3 runs this at login and restart.

if pgrep -u "$UID" -x polybar >/dev/null; then
  pkill -u "$UID" -x polybar
  while pgrep -u "$UID" -x polybar >/dev/null; do
    sleep 0.2
  done
  # Let the tray apps rebuild their icons first. Otherwise Polybar can dock one
  # that is about to vanish, fail, and leave icons over the workspace numbers.
  sleep 1
fi

if systemd-detect-virt --vm --quiet; then
  bar=vm
else
  bar=main
fi

# Battery and charger names differ between laptops. BAT* skips a mouse's battery.
for supply in /sys/class/power_supply/*; do
  name=${supply##*/}
  type=$(cat "$supply/type" 2>/dev/null)
  if [[ $type == Battery && $name == BAT* ]]; then
    export POLYBAR_BATTERY=$name
  elif [[ $type == Mains ]]; then
    export POLYBAR_ADAPTER=$name
  fi
done

# --config, because Polybar would otherwise read Parrot's own ~/.config/polybar/config
exec polybar --config="$HOME/.config/polybar/config.ini" "$bar" \
  >"${XDG_RUNTIME_DIR:-/tmp}/polybar.log" 2>&1
