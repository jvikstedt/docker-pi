#!/usr/bin/env bash
set -e

IMAGE="ubuntu-pi"

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"

docker run --rm -it \
  --cap-add=NET_ADMIN \
  --cap-add=NET_RAW \
  -h pi \
  -e LLM_HOST="${LLM_HOST:-192.168.1.100}" \
  -v "$(pwd):/workspace" \
  -v "${SCRIPT_DIR}/pi-agent:/home/ubuntu/.pi/agent" \
  -w /workspace \
  "$IMAGE" \
  "$@"
