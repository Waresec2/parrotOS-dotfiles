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

sync_mode
while read -r _; do
  sync_mode
done < <(i3-msg -t subscribe -m '["window", "workspace"]')
