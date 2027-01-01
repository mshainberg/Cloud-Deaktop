#!/usr/bin/env bash
set -euo pipefail

export DISPLAY=:1
export HOME=/tmp/matthew-session
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_RUNTIME_DIR=/tmp/matthew-runtime

mkdir -p "$HOME" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

# Start XFCE inside a real D-Bus session so its panel, settings daemon,
# file manager and application launchers can communicate correctly.
dbus-launch --exit-with-session startxfce4 &
DESKTOP_PID=$!

# Wait for the XFCE settings daemon before applying the wallpaper.
for i in $(seq 1 30); do
    if pgrep -u "$(id -u)" xfconfd >/dev/null 2>&1; then
        break
    fi
    sleep 1
done

WALLPAPER=/usr/share/backgrounds/matthew-cloud-desktop.png
for BASE in \
    /backdrop/screen0/monitor0/workspace0 \
    /backdrop/screen0/monitorVirtual-1/workspace0 \
    /backdrop/screen0/monitor0; do
    xfconf-query -c xfce4-desktop -p "$BASE/last-image" --create -t string -s "$WALLPAPER" 2>/dev/null || true
    xfconf-query -c xfce4-desktop -p "$BASE/image-path" --create -t string -s "$WALLPAPER" 2>/dev/null || true
    xfconf-query -c xfce4-desktop -p "$BASE/image-style" --create -t int -s 5 2>/dev/null || true
done

xfdesktop --reload 2>/dev/null || true
wait "$DESKTOP_PID"
