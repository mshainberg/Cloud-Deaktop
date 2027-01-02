#!/usr/bin/env bash
set -u

LOG="/tmp/matthew-public-port.log"
exec >>"$LOG" 2>&1

echo "===== Matthew Linux Cloud startup: $(date -Is) ====="
mkdir -p /tmp/matthew-session
chmod 700 /tmp/matthew-session

# Keep the desktop supervisor running after Codespaces starts or resumes.
if [ ! -f /tmp/matthew-supervisord.pid ] || ! kill -0 "$(cat /tmp/matthew-supervisord.pid)" 2>/dev/null; then
  rm -f /tmp/matthew-supervisord.pid
  nohup /usr/bin/supervisord -c /etc/supervisor/conf.d/matthew.conf >/tmp/matthew-supervisord-launch.log 2>&1 </dev/null &
fi

# Some recovery/older images have the GitHub CLI missing even though the
# Dockerfile requests it. Install it on demand so port visibility can still
# be repaired automatically.
if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI missing; installing it..."
  if ! sudo apt-get update || ! sudo apt-get install -y gh; then
    echo "ERROR: Could not install GitHub CLI."
    exit 1
  fi
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: GitHub CLI is still unavailable."
  exit 1
fi

if [ -z "${GITHUB_TOKEN:-}" ] || [ -z "${CODESPACE_NAME:-}" ]; then
  echo "ERROR: GITHUB_TOKEN or CODESPACE_NAME is missing."
  exit 1
fi

export GH_TOKEN="$GITHUB_TOKEN"

# Wait for noVNC to answer locally before changing the forwarded port.
ready=0
for i in $(seq 1 120); do
  if curl -fsS http://127.0.0.1:6080/vnc.html >/dev/null; then
    ready=1
    break
  fi
  sleep 2
done

if [ "$ready" -ne 1 ]; then
  echo "ERROR: noVNC did not become ready within 4 minutes."
  exit 1
fi

# Retry briefly in case Codespaces has not finished registering the port.
for attempt in $(seq 1 10); do
  echo "Setting port 6080 public (attempt $attempt)..."
  if gh codespace ports visibility 6080:public -c "$CODESPACE_NAME"; then
    echo "SUCCESS: Port 6080 is public."
    exit 0
  fi
  sleep 5
done

echo "ERROR: GitHub CLI could not make port 6080 public after 10 attempts."
exit 1
