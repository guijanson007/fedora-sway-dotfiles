#!/usr/bin/env bash
# Toggle the Omarchy-style Rofi hub menu ($mod + Space).
if pgrep -u "$USER" -x rofi >/dev/null 2>&1; then
  pkill -u "$USER" -x rofi
  exit 0
fi

exec "$HOME/.local/bin/omarchy-menu" "$@"
