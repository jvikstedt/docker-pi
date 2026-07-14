#!/usr/bin/env bash
set -e

IMAGE="ubuntu-pi"

docker run --rm -it \
  --cap-add=NET_ADMIN \
  --cap-add=NET_RAW \
  -h pi \
  -e LLM_HOST="${LLM_HOST:-192.168.1.100}" \
  -v "$(pwd):/workspace" \
  -w /workspace \
  "$IMAGE" \
  "$@"
