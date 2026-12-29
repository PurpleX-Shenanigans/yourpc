#!/usr/bin/env bash
set -euo pipefail

CONTAINER_NAME="yourpc"
IMAGE="${IMAGE:-lscr.io/linuxserver/webtop:ubuntu-kde}"
DATA_DIR="$(pwd)/desktop-data"
TUNNEL_LOG="$(mktemp)"

cleanup() {
  if [[ -n "${CF_PID:-}" ]]; then
    kill "$CF_PID" 2>/dev/null || true
  fi
  rm -f "$TUNNEL_LOG"
}
trap cleanup EXIT INT TERM

# 1. Generate a random password unless provided via env/Codespaces Secret
PC_USER="${CUSTOM_USER:-cloudpc}"
PC_PASS="${PASSWORD:-$(openssl rand -base64 12)}"

# 2. Install cloudflared matching the host architecture
if ! command -v cloudflared >/dev/null 2>&1; then
  ARCH="$(dpkg --print-architecture)"
  DEB_URL="https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH}.deb"
  TMP_DEB="$(mktemp --suffix=.deb)"
  curl -fsSL "$DEB_URL" -o "$TMP_DEB"
  sudo dpkg -i "$TMP_DEB"
  rm -f "$TMP_DEB"
fi

# 3. Replace existing container using exact name match
if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
  docker rm -f "$CONTAINER_NAME" >/dev/null
fi

mkdir -p "$DATA_DIR"

docker run -d \
  --name "$CONTAINER_NAME" \
  --shm-size="1gb" \
  -p 3000:3000 \
  -e CUSTOM_USER="$PC_USER" \
  -e PASSWORD="$PC_PASS" \
  -v "${DATA_DIR}:/config" \
  "$IMAGE" >/dev/null

# 4. Wait until the trycloudflare URL actually appears
cloudflared tunnel --no-autoupdate --url http://localhost:3000 >"$TUNNEL_LOG" 2>&1 &
CF_PID=$!

echo "Starting Cloudflare Tunnel..."
URL=""
for _ in $(seq 1 30); do
  URL="$(grep -oE 'https://[a-zA-Z0-9-]+\.trycloudflare\.com' "$TUNNEL_LOG" | head -n1 || true)"
  [[ -n "$URL" ]] && break
  sleep 1
done

if [[ -z "$URL" ]]; then
  echo "Failed to obtain tunnel URL. Logs:"
  cat "$TUNNEL_LOG"
  exit 1
fi

echo ""
echo "Desktop URL: $URL"
echo "Username:    $PC_USER"
echo "Password:    $PC_PASS"
echo "Data volume: $DATA_DIR (delete it for a fresh workspace)"
echo ""
echo "Press Ctrl+C to stop the tunnel."
wait "$CF_PID"
