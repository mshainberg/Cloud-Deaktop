#!/usr/bin/env bash
set -euo pipefail
export DISPLAY=:1
export HOME=/tmp/matthew-session
mkdir -p "$HOME"
startxfce4 &
DESKTOP_PID=$!
sleep 8
xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/image-path --create -t string -s /usr/share/backgrounds/matthew-cloud-desktop.png 2>/dev/null || true
wait "$DESKTOP_PID"
