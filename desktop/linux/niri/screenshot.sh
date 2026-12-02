#!/usr/bin/env bash
# Capture and open in satty, which handles copy / annotate / save.
#   screenshot.sh screen | region
# In satty: Enter = copy + save to ~/Pictures/Screenshots + close.
set -euo pipefail

case "${1:-region}" in
  screen) args=(-o "$(niri msg --json focused-output | jq -r .name)") ;;
  region) args=(-g "$(slurp)") || exit 0 ;;
  *) echo "usage: $0 screen|region" >&2; exit 2 ;;
esac

grim "${args[@]}" - | satty --filename - \
  --output-filename "$HOME/Pictures/Screenshots/Screenshot-%Y-%m-%d-%H%M%S.png" \
  --copy-command wl-copy \
  --actions-on-enter save-to-clipboard,save-to-file,exit \
  --early-exit save \
  --initial-tool arrow
