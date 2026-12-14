#!/usr/bin/env bash

export XDG_RUNTIME_DIR="/run/user/$(id -u $SENDER_USER)"
export WAYLAND_DISPLAY="wayland-0"
ALERT_SCRIPT="sudo ./keyboard_alert.sh 2"

"$HOME/.nix-profile/bin/swaync-client" --skip-wait --hide-all

status=$1
if [[ $status -eq 0 ]]; then
  notify-send "No mommy put it back pwp" -u low
  $ALERT_SCRIPT
else
  notify-send "Thank you for plugging me mommy ~" -u low
  $ALERT_SCRIPT
fi
