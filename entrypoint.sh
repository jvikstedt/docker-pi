#!/usr/bin/env bash
set -e

# LAN IP you want to allow
ALLOWED_IP="${LLM_HOST:-192.168.1.100}"

# Block all outbound traffic by default
iptables -P OUTPUT DROP

# Allow loopback
iptables -A OUTPUT -o lo -j ACCEPT

# Allow access to specific LAN IP
iptables -A OUTPUT -d "$ALLOWED_IP" -j ACCEPT

# DNS is deliberately not allowed: lookups get forwarded to the internet, so they
# could carry data out. LLM_HOST must therefore be an IP address.

# Opt-in: forward the published port to the service on the container's loopback
# (needs the route_localnet sysctl set in run.sh), and allow only its replies out
if [ -n "${EXPOSE_PORT:-}" ]; then
  iptables -t nat -A PREROUTING ! -i lo -p tcp --dport "$EXPOSE_PORT" -j DNAT --to-destination "127.0.0.1:$EXPOSE_PORT"
  iptables -A OUTPUT -p tcp --sport "$EXPOSE_PORT" -m conntrack --ctstate ESTABLISHED -j ACCEPT
fi

export HOME=/home/ubuntu
AGENT_UID="$(id -u ubuntu)"
AGENT_GID="$(id -g ubuntu)"

if [ $# -eq 0 ]; then
  exec setpriv --reuid="$AGENT_UID" --regid="$AGENT_GID" --init-groups pi
else
  exec setpriv --reuid="$AGENT_UID" --regid="$AGENT_GID" --init-groups "$@"
fi
