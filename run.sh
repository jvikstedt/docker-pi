#!/usr/bin/env bash
set -e

IMAGE="ubuntu-pi"

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"

# Opt-in: publish one container port on the host's loopback
PORT_ARGS=()
if [ -n "${EXPOSE_PORT:-}" ]; then
  for port in "$EXPOSE_PORT" "${HOST_PORT:-$EXPOSE_PORT}"; do
    if ! [[ "$port" =~ ^[1-9][0-9]{0,4}$ ]] || [ "$port" -gt 65535 ]; then
      echo "EXPOSE_PORT and HOST_PORT must be port numbers (1-65535), got: $port" >&2
      exit 1
    fi
  done
  PORT_ARGS=(
    --sysctl net.ipv4.conf.all.route_localnet=1
    -p "127.0.0.1:${HOST_PORT:-$EXPOSE_PORT}:${EXPOSE_PORT}"
    -e EXPOSE_PORT="$EXPOSE_PORT"
  )
fi

docker run --rm -it \
  --cap-add=NET_ADMIN \
  --cap-add=NET_RAW \
  "${PORT_ARGS[@]}" \
  -h pi \
  -e LLM_HOST="${LLM_HOST:-192.168.1.100}" \
  -v "$(pwd):/workspace" \
  -v "${SCRIPT_DIR}/pi-agent:/home/ubuntu/.pi/agent" \
  -w /workspace \
  "$IMAGE" \
  "$@"
