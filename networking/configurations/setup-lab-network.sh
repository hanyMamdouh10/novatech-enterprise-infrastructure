#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Please run with sudo: sudo $0 {up|down}"
  exit 1
fi

ACTION="${1:-}"

cleanup() {
  for ns in hr-pc fin-pc srv-core nt-router; do
    ip netns del "$ns" 2>/dev/null || true
  done
  echo "[OK] Cleaned up NovaTech lab namespaces."
}

setup() {
  cleanup

  # 1. Create namespaces
  ip netns add hr-pc
  ip netns add fin-pc
  ip netns add srv-core
  ip netns add nt-router

  # 2. Create and attach veth pairs
  ip link add veth-hr type veth peer name veth-r-hr
  ip link set veth-hr netns hr-pc
  ip link set veth-r-hr netns nt-router

  ip link add veth-fin type veth peer name veth-r-fin
  ip link set veth-fin netns fin-pc
  ip link set veth-r-fin netns nt-router

  ip link add veth-srv type veth peer name veth-r-srv
  ip link set veth-srv netns srv-core
  ip link set veth-r-srv netns nt-router

  # 3. Assign IPs and bring interfaces UP
  ip netns exec hr-pc ip addr add 10.10.10.50/24 dev veth-hr
  ip netns exec hr-pc ip link set veth-hr up
  ip netns exec hr-pc ip link set lo up
  ip netns exec nt-router ip addr add 10.10.10.1/24 dev veth-r-hr
  ip netns exec nt-router ip link set veth-r-hr up

  ip netns exec fin-pc ip addr add 10.10.20.50/24 dev veth-fin
  ip netns exec fin-pc ip link set veth-fin up
  ip netns exec fin-pc ip link set lo up
  ip netns exec nt-router ip addr add 10.10.20.1/24 dev veth-r-fin
  ip netns exec nt-router ip link set veth-r-fin up

  ip netns exec srv-core ip addr add 10.10.40.10/24 dev veth-srv
  ip netns exec srv-core ip link set veth-srv up
  ip netns exec srv-core ip link set lo up
  ip netns exec nt-router ip addr add 10.10.40.1/24 dev veth-r-srv
  ip netns exec nt-router ip link set veth-r-srv up
  ip netns exec nt-router ip link set lo up

  # 4. Default gateways and kernel IP forwarding
  ip netns exec hr-pc ip route add default via 10.10.10.1
  ip netns exec fin-pc ip route add default via 10.10.20.1
  ip netns exec srv-core ip route add default via 10.10.40.1
  ip netns exec nt-router sysctl -q -w net.ipv4.ip_forward=1

  # 5. Stateful Default-Deny Firewall (ADR-04)
  ip netns exec nt-router iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
  ip netns exec nt-router iptables -A FORWARD -s 10.10.10.0/24 -d 10.10.40.10 -j ACCEPT
  ip netns exec nt-router iptables -A FORWARD -s 10.10.20.0/24 -d 10.10.40.10 -j ACCEPT
  ip netns exec nt-router iptables -P FORWARD DROP

  echo "[OK] NovaTech segmented lab network is UP."
}

case "$ACTION" in
  up)   setup ;;
  down) cleanup ;;
  *)    echo "Usage: sudo $0 {up|down}"; exit 1 ;;
esac
