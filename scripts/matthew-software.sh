#!/usr/bin/env bash
set -u

# Keep Flathub available to the desktop user without requiring system-wide
# Flatpak helper services.
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo >/tmp/matthew-flatpak-setup.log 2>&1 || true

# Try GNOME Software first. If its backend cannot start in this container,
# open the Flathub catalogue in Chromium so the Software icon still works.
if command -v gnome-software >/dev/null 2>&1; then
  gnome-software --mode=overview >/tmp/matthew-software.log 2>&1 &
  sleep 4
  if pgrep -x gnome-software >/dev/null 2>&1; then
    exit 0
  fi
fi

exec /usr/local/bin/matthew-chromium --app=https://flathub.org/apps
