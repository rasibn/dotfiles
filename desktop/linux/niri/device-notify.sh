#!/usr/bin/env bash
# Notify when a USB device is plugged in or removed (hubs are skipped).
# Bluetooth connects are notified by blueman-applet; drives by udiskie.
set -uo pipefail

declare -A props
udevadm monitor --udev --subsystem-match=usb/usb_device --property | while IFS= read -r line; do
  if [ -n "$line" ]; then
    [[ $line == *=* ]] && props["${line%%=*}"]="${line#*=}"
    continue
  fi
  # Blank line: end of one event.
  action="${props[ACTION]:-}"
  if [[ $action == add || $action == remove ]] && [[ ${props[ID_USB_INTERFACES]:-} != :09* ]]; then
    vendor="${props[ID_VENDOR]:-${props[ID_VENDOR_FROM_DATABASE]:-}}"
    model="${props[ID_MODEL]:-${props[ID_MODEL_FROM_DATABASE]:-${props[PRODUCT]:-USB device}}}"
    vendor="${vendor//_/ }" model="${model//_/ }"
    # Skip the vendor when the model already starts with it ("Keychron K3").
    if [[ -z $vendor || $model == "$vendor"* ]]; then name="$model"; else name="$vendor $model"; fi
    if [ "$action" = add ]; then
      notify-send --app-name Devices --icon drive-removable-media "Connected" "$name"
    else
      notify-send --app-name Devices --icon drive-removable-media "Disconnected" "$name"
    fi
  fi
  props=()
done
