#!/usr/bin/env bash
set -u

URL="${1:-}"
if [[ "$URL" =~ ^flatpak\+https://dl\.flathub\.org/repo/appstream/([A-Za-z0-9._-]+)\.flatpakref$ ]]; then
  APP_ID="${BASH_REMATCH[1]}"
  REF_URL="${URL#flatpak+}"
else
  echo "Unsupported Flathub install link: $URL"
  read -r -p "Press Enter to close..."
  exit 2
fi

echo "Matthew Linux Cloud — Flatpak installer"
echo "Application: $APP_ID"
echo

# Ensure the Flathub remote exists in the same per-user installation used
# for app installs. The desktop session is intentionally session-local.
if ! flatpak remote-list --user | awk '$1 == "flathub" { found=1 } END { exit !found }'; then
  echo "Adding Flathub to this user's Flatpak installation..."
  if ! flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo; then
    echo "ERROR: Could not add the Flathub user remote."
    read -r -p "Press Enter to close..."
    exit 1
  fi
fi

echo "Installing $APP_ID..."
if flatpak install --user --noninteractive --assumeyes "$REF_URL"; then
  echo
  if flatpak info --user "$APP_ID" >/dev/null 2>&1; then
    echo "Installation successful. Launching $APP_ID..."
    exec flatpak run --user "$APP_ID"
  fi
  echo "Install command succeeded, but Flatpak cannot find $APP_ID in the user installation."
  echo "Installed apps:"
  flatpak list --user --app
  read -r -p "Press Enter to close..."
  exit 1
else
  RESULT=$?
  echo
  echo "Installation failed (exit code $RESULT). Full Flatpak output is shown above."
  echo "Useful diagnostics:"
  flatpak remotes --user
  flatpak --version
  read -r -p "Press Enter to close..."
  exit "$RESULT"
fi
