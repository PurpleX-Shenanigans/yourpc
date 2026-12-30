#!/bin/bash

# Configuration
CONTAINER_NAME="cloud-pc-kde"
PORT=3000
IMAGE="lscr.io/linuxserver/webtop:ubuntu-kde"

if [ -n "${PASSWORD:-}" ]; then
    PC_PASS="$PASSWORD"
    PASS_DISPLAY="(set via Codespaces secret)"
else
    PC_PASS="$(openssl rand -base64 12) ([!] Tip: Make a new password via GitHub Secrets; check README.md for more information)"
    PASS_DISPLAY="$PC_PASS"
fi

echo "booting up the pc... thanks for using yourpc :)"

if [ "$(docker ps -aq -f name=${CONTAINER_NAME})" ]; then
    echo "[*] cleaning dead containers... "
    docker stop ${CONTAINER_NAME} >/dev/null 2>&1
    docker rm ${CONTAINER_NAME} >/dev/null 2>&1
fi

docker run -d \
  --name ${CONTAINER_NAME} \
  --restart unless-stopped \
  --security-opt seccomp=unconfined \
  -p ${PORT}:3000 \
  --shm-size="1gb" \
  -v yourpc-data:/config \
  -e CUSTOM_USER="cloudpc" \
  -e PASSWORD="$PC_PASS" \
  ${IMAGE}

if [ $? -ne 0 ]; then
    echo "[-] failed to start the docker container."
    exit 1
fi

echo ""
echo "=========================================="
echo "  yippie it turned on"
echo "  username: cloudpc"
echo "  password: $PASS_DISPLAY"
echo "  data: ./desktop-data"
echo "------------------------------------------"
echo "  Save session: Ctrl+Shift+C, then ./save.sh"
echo "  Stop tunnel:  Ctrl+Shift+C, then sudo rm -rf desktop-data"
echo "  Delete data:  Ctrl+Shift+C, then docker volume rm yourpc-data"
echo "=========================================="
echo -n "  Public URL: "

if [ -n "${CODESPACE_NAME:-}" ] && [ -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]; then
    echo "https://${CODESPACE_NAME}-${PORT}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
else
    echo "http://localhost:${PORT}"
fi
