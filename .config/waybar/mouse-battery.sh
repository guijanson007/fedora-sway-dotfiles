#!/bin/bash

device=$(upower -e 2>/dev/null | grep -m1 '/devices/mouse_')
if [ -z "$device" ]; then
  echo '{"text": ""}'
  exit 0
fi

info=$(upower -i "$device" 2>/dev/null)
if [ -z "$info" ]; then
  echo '{"text": ""}'
  exit 0
fi

present=$(awk -F':[[:space:]]*' '/^[[:space:]]*present:/ {print $2; exit}' <<< "$info")
if [ "$present" = "no" ]; then
  echo '{"text": ""}'
  exit 0
fi

model=$(awk -F':[[:space:]]*' '/^[[:space:]]*model:/ {print $2; exit}' <<< "$info")
[ -n "$model" ] || model="Wireless Mouse"

state=$(awk -F':[[:space:]]*' '/^[[:space:]]*state:/ {print $2; exit}' <<< "$info")
level=$(awk -F':[[:space:]]*' '/^[[:space:]]*battery-level:/ {print $2; exit}' <<< "$info")
pct_line=$(awk -F':[[:space:]]*' '/^[[:space:]]*percentage:/ {print $2; exit}' <<< "$info")
pct=$(grep -oE '^[0-9]+' <<< "$pct_line")

if [ -z "$pct" ]; then
  case "$level" in
    full) pct=100 ;;
    high) pct=75 ;;
    normal) pct=55 ;;
    low) pct=10 ;;
    critical) pct=5 ;;
  esac
fi

if [ -z "$pct" ]; then
  echo '{"text": ""}'
  exit 0
fi

case "$state" in
  charging)
    text="󰍽 󰂄 ${pct}%"
    class="charging"
    state_label="Charging"
    ;;
  fully-charged)
    text="󰍽 ${pct}%"
    class="full"
    state_label="Fully charged"
    ;;
  pending-charge)
    text="󰍽 󰚥 ${pct}%"
    class="charging"
    state_label="Plugged in"
    ;;
  *)
    text="󰍽 ${pct}%"
    state_label="Discharging"
    if [ "$level" = "critical" ] || [ "$pct" -le 10 ]; then
      class="critical"
    elif [ "$level" = "low" ] || [ "$pct" -le 20 ]; then
      class="warning"
    elif [ "$level" = "full" ] || [ "$pct" -ge 95 ]; then
      class="full"
    else
      class="discharging"
    fi
    ;;
esac

if [ -n "$level" ] && [ "$level" != "none" ] && [ "$level" != "unknown" ]; then
  level_cap="${level^}"
  battery_line="Battery: ${pct}% (${level_cap})"
else
  battery_line="Battery: ${pct}%"
fi

tooltip="${model}
${battery_line}
Status: ${state_label}"

jq -cn \
  --arg text "$text" \
  --arg tooltip "$tooltip" \
  --arg class "$class" \
  '{text: $text, tooltip: $tooltip, class: $class}'
