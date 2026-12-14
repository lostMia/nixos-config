#!/usr/bin/env bash
set -eu

interface=org.freedesktop.UPower.PowerProfiles
property=("$interface" /org/freedesktop/UPower/PowerProfiles "$interface" ActiveProfile)
profile=$(busctl --system --json=short get-property "${property[@]}" | jq -r .data)

if [[ ${1:-} == cycle ]]; then
  case "$profile" in
    power-saver) next=balanced ;;
    balanced) next=performance ;;
    performance) next=power-saver ;;
    *) exit 1 ;;
  esac
  exec busctl --system set-property "${property[@]}" s "$next"
fi

battery=/sys/class/power_supply/BAT1
awk -v profile="${profile:-unknown}" '
  NR == 1 { current = $1 }
  NR == 2 { printf "{\"text\":\"%.1fW\",\"alt\":\"%s\",\"tooltip\":\"Power profile: %s\"}\n", current * $1 / 1e12, profile, profile }
' "$battery/current_now" "$battery/voltage_now"
