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


    # Configure desktop icons and application shortcuts on every fresh session.
    DESKTOP_DIR="$HOME/Desktop"
    mkdir -p "$DESKTOP_DIR"
    make_shortcut() {
        local file="$1" name="$2" command="$3" icon="$4"
        cat > "$DESKTOP_DIR/$file.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$name
Exec=$command
Icon=$icon
Terminal=false
StartupNotify=true
EOF
        chmod +x "$DESKTOP_DIR/$file.desktop"
    }
    make_shortcut chromium "Chromium" "/usr/local/bin/matthew-chromium %U" /usr/share/icons/hicolor/scalable/apps/chromium-logo.svg
    make_shortcut terminal "Terminal" "xfce4-terminal" /usr/share/icons/hicolor/scalable/apps/terminal-white.svg
    make_shortcut file-manager "File Manager" "thunar" /usr/share/icons/hicolor/scalable/apps/file-manager-white.svg
    make_shortcut vlc "VLC Media Player" "vlc" vlc
    make_shortcut writer "LibreOffice Writer" "libreoffice --writer" libreoffice-writer
    make_shortcut calc "LibreOffice Calc" "libreoffice --calc" libreoffice-calc
    make_shortcut impress "LibreOffice Impress" "libreoffice --impress" libreoffice-impress
    make_shortcut apps "Applications" "xfce4-appfinder" applications-other
    make_shortcut software "Software" "/usr/local/bin/matthew-software" system-software-install
    mkdir -p "$HOME/.local/share/applications"
    cat > "$HOME/.local/share/applications/matthew-software.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Software
Comment=Browse and install apps from Flathub
Exec=/usr/local/bin/matthew-software
Icon=system-software-install
Terminal=false
Categories=System;PackageManager;
StartupNotify=true
EOF
    chmod +x "$HOME/.local/share/applications/matthew-software.desktop"

    # Make launchers visible in the XFCE Applications menu as well as on the desktop.
    xdg-mime default matthew-chromium.desktop text/html
    xdg-mime default matthew-chromium.desktop x-scheme-handler/http
    xdg-mime default matthew-chromium.desktop x-scheme-handler/https
    xdg-mime default flatpak-https-handler.desktop x-scheme-handler/flatpak+https
    mkdir -p "$HOME/.config/xfce4"
    printf 'WebBrowser=chromium\\n' > "$HOME/.config/xfce4/helpers.rc"
    update-desktop-database /usr/share/applications 2>/dev/null || true
    update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

    # Keep the desktop focused on application launchers only; hide Home, File System, and Trash.
    xfconf-query -c xfce4-desktop -p /desktop-icons/style --create -t int -s 2 2>/dev/null || true
    xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-home --create -t bool -s false 2>/dev/null || true
    xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-filesystem --create -t bool -s false 2>/dev/null || true
    xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-trash --create -t bool -s false 2>/dev/null || true

    xfdesktop --reload 2>/dev/null || true
    wait "$DESKTOP_PID"
'
