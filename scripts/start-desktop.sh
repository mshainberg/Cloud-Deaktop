#!/usr/bin/env bash
set -euo pipefail

export DISPLAY=:1
export HOME=/tmp/matthew-session
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_RUNTIME_DIR=/tmp/matthew-runtime

mkdir -p "$HOME" "$XDG_RUNTIME_DIR" /tmp/.ICE-unix /tmp/.X11-unix
chmod 700 "$XDG_RUNTIME_DIR"
chmod 1777 /tmp/.ICE-unix /tmp/.X11-unix

# Run the entire XFCE session and its settings commands on the same
# explicitly-created D-Bus session bus. This avoids XFCE's X11 autolaunch
# fallback, which can produce "Unable to contact settings server".
dbus-run-session -- bash -lc '
    set -e
    export DISPLAY=:1
    export HOME=/tmp/matthew-session
    export XDG_CONFIG_HOME="$HOME/.config"
    export XDG_CACHE_HOME="$HOME/.cache"
    export XDG_RUNTIME_DIR=/tmp/matthew-runtime

    startxfce4 &
    DESKTOP_PID=$!

    # Wait until xfconf is available on this session bus.
    for i in $(seq 1 45); do
        if xfconf-query -c xfce4-desktop -l >/dev/null 2>&1; then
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
'
