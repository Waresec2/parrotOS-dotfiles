#!/bin/bash
#
# Go to the next or previous of workspaces 1-4, wrapping around.
# Usage: workspace.sh next|prev [move]
#   move  take the focused window along

set -euo pipefail

readonly COUNT=4

case "${1:-}" in
  next) step=1 ;;
  prev) step=-1 ;;
  *)
    echo "usage: ${0##*/} next|prev [move]" >&2
    exit 2
    ;;
esac

current=$(i3-msg -t get_workspaces | jq '.[] | select(.focused).num')
target=$(((current - 1 + step + COUNT) % COUNT + 1))

if [[ ${2:-} == move ]]; then
  i3-msg -q "move container to workspace number $target"
fi
i3-msg -q "workspace number $target"
