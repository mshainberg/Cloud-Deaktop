#!/usr/bin/env bash
set -euo pipefail
if [[ -z "${CLOUDFLARED_TUNNEL_TOKEN:-}" ]]; then
  echo "CLOUDFLARED_TUNNEL_TOKEN is not set; Cloudflare Tunnel is disabled."
  exit 0
fi
exec /usr/bin/cloudflared tunnel --no-autoupdate run --token "$CLOUDFLARED_TUNNEL_TOKEN"
