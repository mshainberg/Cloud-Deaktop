#!/usr/bin/env bash
set -euo pipefail
PKG="${1:-}"
if [[ ! "$PKG" =~ ^[a-z0-9][a-z0-9+.-]*$ ]] || ! apt-cache show "$PKG" >/dev/null 2>&1; then
  echo "Invalid or unavailable Ubuntu package: $PKG"
  exit 2
fi
echo "Installing $PKG from Ubuntu APT repositories..."
sudo apt-get update
sudo apt-get install -y --no-install-recommends "$PKG"
update-desktop-database /usr/share/applications 2>/dev/null || true
mapfile -t ENTRIES < <(dpkg-query -L "$PKG" 2>/dev/null | grep -E '/applications/[^/]+\.desktop$' | sort -u || true)
if (("${#ENTRIES[@]}" > 0)); then
  echo
  echo "Desktop launchers installed:"
  printf '  %s\n' "${ENTRIES[@]}"
  DESKTOP_ID="$(basename "${ENTRIES[0]}" .desktop)"
  echo "Launching $DESKTOP_ID..."
  gtk-launch "$DESKTOP_ID" >/tmp/matthew-app-launch.log 2>&1 || {
    echo "The package installed, but its desktop launcher did not start automatically."
    cat /tmp/matthew-app-launch.log
  }
else
  echo
  echo "Installed successfully. This package did not provide a desktop launcher."
fi
