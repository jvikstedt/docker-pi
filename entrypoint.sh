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

# Allow DNS only to the resolver(s) Docker configured for this container
while read -r ns; do
  iptables -A OUTPUT -d "$ns" -p udp --dport 53 -j ACCEPT
  iptables -A OUTPUT -d "$ns" -p tcp --dport 53 -j ACCEPT
done < <(awk '/^nameserver/ { print $2 }' /etc/resolv.conf)

export HOME=/home/ubuntu
AGENT_UID="$(id -u ubuntu)"
AGENT_GID="$(id -g ubuntu)"

if [ $# -eq 0 ]; then
  exec setpriv --reuid="$AGENT_UID" --regid="$AGENT_GID" --init-groups pi
else
  exec setpriv --reuid="$AGENT_UID" --regid="$AGENT_GID" --init-groups "$@"
fi
