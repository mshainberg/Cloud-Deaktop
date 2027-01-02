FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ENV DEBIAN_FRONTEND=noninteractive
USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    xfce4 xfce4-terminal thunar xfce4-goodies \
    xvfb x11vnc novnc websockify supervisor \
    vlc libreoffice \
    dbus-x11 x11-xserver-utils fonts-liberation fonts-dejavu-core \
    ca-certificates curl wget sudo nodejs npm gh xdg-utils xdg-desktop-portal xdg-desktop-portal-gtk desktop-file-utils \
    flatpak gnome-software gnome-software-plugin-flatpak librsvg2-common \
    && printf '%s\n' '<!doctype html>' '<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Matthew Linux Cloud</title></head><body style="margin:0;background:#000"><script>location.replace("/vnc.html?autoconnect=true&resize=scale");</script></body></html>' > /usr/share/novnc/index.html \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Enable Flathub system-wide so users can browse and install additional apps.
RUN flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Install a real Chromium binary instead of Ubuntu's Snap wrapper.
RUN npm install -g playwright@1.55.1 && \
    mkdir -p /opt/ms-playwright /usr/share/xfce4/helpers && \
    PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright playwright install --with-deps chromium && \
    CHROME_BIN="$(find /opt/ms-playwright -type f -name chrome -perm -111 | head -n 1)" && \
    test -n "$CHROME_BIN" && \
    ln -s "$CHROME_BIN" /usr/local/bin/chromium-bin && \
    printf '%s\n' '#!/usr/bin/env bash' 'set -e' 'export HOME="${HOME:-/tmp/matthew-session}"' 'export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/matthew-runtime}"' 'mkdir -p "$HOME/.cache/chromium" "$XDG_RUNTIME_DIR"' 'exec /usr/local/bin/chromium-bin --no-sandbox --disable-dev-shm-usage --disable-gpu --no-first-run --no-default-browser-check --user-data-dir="$HOME/.cache/chromium" "$@"' > /usr/local/bin/matthew-chromium && \
    chmod 755 /usr/local/bin/matthew-chromium && \
    printf '[Desktop Entry]\nName=Chromium Web Browser\nComment=Browse the web\nExec=/usr/local/bin/matthew-chromium %%U\nIcon=chromium-logo\nTerminal=false\nType=Application\nCategories=Network;WebBrowser;\nStartupNotify=true\n' > /usr/share/applications/matthew-chromium.desktop && \
    printf '[Desktop Entry]\nVersion=1.0\nName=Chromium\nIcon=web-browser\nExec=/usr/local/bin/matthew-chromium %%u\nStartupNotify=true\nTerminal=false\nType=Application\nX-XFCE-Category=WebBrowser\nX-XFCE-Commands=/usr/local/bin/matthew-chromium\nX-XFCE-CommandsWithParameter=/usr/local/bin/matthew-chromium \\"%%s\\"\n' > /usr/share/xfce4/helpers/chromium.desktop && \
    printf 'WebBrowser=chromium\n' > /etc/xdg/xfce4/helpers.rc && \
    printf '[Desktop Entry]\nName=Matthew Linux Cloud Apps\nComment=Browse installed applications\nExec=xfce4-appfinder\nIcon=applications-other\nTerminal=false\nType=Application\nCategories=System;Utility;\n' > /usr/share/applications/matthew-applications.desktop && \
    update-desktop-database /usr/share/applications && \
    update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/local/bin/matthew-chromium 200 && \
    update-alternatives --set x-www-browser /usr/local/bin/matthew-chromium && \
    update-alternatives --install /usr/bin/gnome-www-browser gnome-www-browser /usr/local/bin/matthew-chromium 200 && \
    update-alternatives --set gnome-www-browser /usr/local/bin/matthew-chromium && \
    chown -R vscode:vscode /opt/ms-playwright

COPY assets/matthew-cloud-desktop.png /usr/share/backgrounds/matthew-cloud-desktop.png
COPY assets/chromium-logo.svg /usr/share/icons/hicolor/scalable/apps/chromium-logo.svg
COPY assets/terminal-white.svg /usr/share/icons/hicolor/scalable/apps/terminal-white.svg
COPY assets/file-manager-white.svg /usr/share/icons/hicolor/scalable/apps/file-manager-white.svg
COPY scripts/ /opt/matthew/scripts/
COPY .devcontainer/supervisord.conf /etc/supervisor/conf.d/matthew.conf

RUN test -x /usr/bin/xdg-open && \
    ln -sf /opt/matthew/scripts/matthew-software.sh /usr/local/bin/matthew-software && \
    ln -sf /opt/matthew/scripts/matthew-flatpak-handler.sh /usr/local/bin/matthew-flatpak-handler && \
    install -m 0644 /opt/matthew/scripts/flatpak-https-handler.desktop /usr/share/applications/flatpak-https-handler.desktop && \
    chmod +x /opt/matthew/scripts/*.sh && \
    gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true; \
    update-desktop-database /usr/share/applications 2>/dev/null || true; \
    chown -R vscode:vscode /opt/matthew

USER vscode
ENV DISPLAY=:1
CMD ["/bin/bash", "-lc", "/opt/matthew/scripts/reset-session.sh && exec /usr/bin/supervisord -c /etc/supervisor/conf.d/matthew.conf"]
