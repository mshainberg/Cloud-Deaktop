#!/usr/bin/env bash
set -euo pipefail

URL="${1:-}"
case "$URL" in
  flatpak+https://dl.flathub.org/repo/appstream/*.flatpakref)
    URL="${URL#flatpak+}"
    ;;
  *)
    zenity --error --title="Matthew Linux Cloud" --text="This is not a supported Flathub install link." 2>/dev/null || true
    exit 2
    ;;
esac

# Use a visible terminal so Flatpak can show the app details and ask for
# confirmation before installing. Never silently approve an installation.
exec xfce4-terminal --disable-server --title="Install Flatpak application" --hold --command="bash -lc 'flatpak install --user \"$URL\"; result=\$?; echo; if [ \$result -eq 0 ]; then echo Installation finished.; else echo Installation failed with exit code \$result.; fi; read -r -p \"Press Enter to close...\"'"
