#!/bin/bash
#
# For the Fedora host, not for Parrot. Puts i3 in its "vm" mode while a
# virt-manager or virt-viewer VM window has focus, and back afterwards.

# Print the mode the focused window calls for: vm or default.
wanted_mode() {
  i3-msg -t get_tree | jq -r '
    [.. | objects | select(.focused? == true)][0].window_properties // {}
    | (.class // "" | ascii_downcase) as $class
    | if $class == "virt-viewer"
         or ($class == "virt-manager" and (.title // "" | contains(" on QEMU/KVM")))
      then "vm" else "default" end'
}

sync_mode() {
  local wanted current
  wanted=$(wanted_mode)
  current=$(i3-msg -t get_binding_state | jq -r .name)
  # Only swap vm and default, so other modes such as resize are left alone
  if [[ $current == @(vm|default) && $current != "$wanted" ]]; then
    i3-msg -q "mode \"$wanted\""
  fi
}

# i3 starts this again on every reload (exec_always), so stop the copy an
# earlier start left running. The lock keeps two quick reloads from racing.
stop_old_copy() {
  local pidfile=${XDG_RUNTIME_DIR:-/tmp}/i3-vm-keys.pid old
  exec 9>>"$pidfile.lock"
  flock 9
  old=$(cat "$pidfile" 2>/dev/null)
  # Check the name too, in case the old number now belongs to something else
  if [[ $old =~ ^[0-9]+$ && $old != "$$" &&
    $(ps -o args= -p "$old" 2>/dev/null) == *vm-keys.sh* ]]; then
    kill "$old"
  fi
  echo "$$" >"$pidfile"
  exec 9>&-
}

stop_old_copy
exec 3< <(i3-msg -t subscribe -m '["window", "workspace"]')
listener=$!
# Stop the listener with this script, or it would be left running
trap 'kill "$listener" 2>/dev/null' EXIT
trap 'exit 0' TERM INT HUP

sync_mode
while read -r _ <&3; do
  sync_mode
done
