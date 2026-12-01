#!/bin/bash
# Lock with a blurred copy of the wallpaper currently shown by swaybg (follows theme changes).
# Keep POSIX-sh compatible because rofi powermenu invokes this via `sh`.

before_sleep=""
if [ "${1:-}" = "--before-sleep" ]; then
    before_sleep="--before-sleep"
fi

if ! pgrep -xu "$USER" -x swaylock >/dev/null; then
    img=$(pgrep -a swaybg | head -n1 | sed -nE 's/.* -i +(.+) +-m .*/\1/p')
    [ -f "$img" ] || img="$HOME/Pictures/Wallpapers/wallpaper.png"

    # Stock swaylock can't blur, so blur with ImageMagick and cache the result.
    cache="${XDG_CACHE_HOME:-$HOME/.cache}/swaylock"
    mkdir -p "$cache"
    key=$(printf '%s' "$img$(stat -c %Y "$img")" | md5sum | cut -d' ' -f1)
    blurred="$cache/$key.png"
    if [ ! -f "$blurred" ]; then
        magick "$img" -resize 2560x -blur 0x10 "$blurred.tmp.png" && mv "$blurred.tmp.png" "$blurred"
    fi
    [ -f "$blurred" ] && img="$blurred"

    swaylock \
        -f \
        -i "$img" \
        -s fill \
        --indicator-radius 50 \
        --indicator-thickness 5 \
        --ring-color 3b4252 \
        --key-hl-color 880033 \
        --line-color 00000000 \
        --inside-color 00000088 \
        --separator-color 00000000
fi

# Single-instance, suspend-aware, lid-aware fingerprint watcher.
# Password works in swaylock at any time; fingerprint unlocks via SIGUSR1.
nohup "$HOME/.local/bin/swaylock-fprint" $before_sleep >/dev/null 2>&1 &
