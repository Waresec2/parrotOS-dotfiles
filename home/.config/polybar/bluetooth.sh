#!/bin/bash
#
# Print the Bluetooth status for Polybar: off, on, or the connected device.

# The timeout is for machines with no Bluetooth service, where bluetoothctl
# would wait forever.
bt() {
  timeout 2 bluetoothctl "$@" 2>/dev/null
}

if ! bt show | grep -q 'Powered: yes'; then
  echo 'BT off'
  exit
fi

device=$(bt devices Connected | head -n 1 | cut -d ' ' -f 3-)
echo "BT ${device:-on}"
