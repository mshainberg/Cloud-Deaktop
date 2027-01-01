FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04
ENV DEBIAN_FRONTEND=noninteractive
USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    xfce4 xfce4-terminal thunar xfce4-goodies \
    xvfb x11vnc novnc websockify supervisor \
    vlc libreoffice \
    dbus-x11 x11-xserver-utils fonts-liberation fonts-dejavu-core \
    ca-certificates curl wget sudo nodejs npm xdg-utils \
    && printf '%s\\n' '<!doctype html>' '<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Matthew Linux Cloud</title></head><body style="margin:0;background:#000"><script>location.replace("/vnc.html?autoconnect=true&resize=scale");</script></body></html>' > /usr/share/novnc/index.html \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install a real Chromium binary (not Ubuntu's Snap wrapper).
RUN npm install -g playwright@1.55.1 && \
    mkdir -p /opt/ms-playwright && \
    PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright playwright install --with-deps chromium && \
    CHROME_BIN="$(find /opt/ms-playwright -type f -name chrome -perm -111 | head -n 1)" && \
    test -n "$CHROME_BIN" && ln -s "$CHROME_BIN" /usr/local/bin/chromium-bin && \
    printf '%s\\n' '#!/usr/bin/env bash' 'set -e' 'export HOME="${HOME:-/tmp/matthew-session}"' 'export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/matthew-runtime}"' 'mkdir -p "$HOME/.cache/chromium" "$XDG_RUNTIME_DIR"' 'exec /usr/local/bin/chromium-bin --no-sandbox --disable-dev-shm-usage --disable-gpu --no-first-run --no-default-browser-check --user-data-dir="$HOME/.cache/chromium" "$@"' > /usr/local/bin/matthew-chromium && \
    chmod 755 /usr/local/bin/matthew-chromium && \
    printf '[Desktop Entry]\\nName=Chromium\\nComment=Web browser\\nExec=/usr/local/bin/matthew-chromium %%U\\nIcon=web-browser\\nType=Application\\nCategories=Network;WebBrowser;\\nStartupNotify=true\\n' > /usr/share/applications/chromium.desktop && \
    update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/local/bin/matthew-chromium 200 && \
    update-alternatives --set x-www-browser /usr/local/bin/matthew-chromium && \
    update-alternatives --install /usr/bin/gnome-www-browser gnome-www-browser /usr/local/bin/matthew-chromium 200 && \
    update-alternatives --set gnome-www-browser /usr/local/bin/matthew-chromium && \
    xdg-mime default chromium.desktop text/html && \
    xdg-mime default chromium.desktop x-scheme-handler/http && \
    xdg-mime default chromium.desktop x-scheme-handler/https && \
    chown -R vscode:vscode /opt/ms-playwright

COPY assets/matthew-cloud-desktop.png /usr/share/backgrounds/matthew-cloud-desktop.png
COPY scripts/ /opt/matthew/scripts/
COPY .devcontainer/supervisord.conf /etc/supervisor/conf.d/matthew.conf

RUN chmod +x /opt/matthew/scripts/*.sh && chown -R vscode:vscode /opt/matthew
USER vscode
ENV DISPLAY=:1
CMD ["/bin/bash", "-lc", "/opt/matthew/scripts/reset-session.sh && exec /usr/bin/supervisord -c /etc/supervisor/conf.d/matthew.conf"]
