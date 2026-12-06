# Enterprise Routing, Segmentation & Verification — NovaTech Solutions

## 1. Lab Implementation Overview
To validate NovaTech's Layer 2/3 design (`ADR-01` and `ADR-04`) without consuming VM RAM, the departmental network was built using native **Linux Network Namespaces** (`ip netns`), `veth` virtual pairs, kernel IP forwarding (`net.ipv4.ip_forward=1`), and stateful `iptables` filtering.

> **Production vs. Lab Scope:** In production, Inter-VLAN routing and segmentation run on dedicated L3 switches (`802.1Q` trunks) and a hardware/virtual firewall appliance. In this lab, `nt-router` enforces the exact same Layer 3 routing and default-deny forwarding logic directly inside the Linux kernel.

## 2. Implemented Lab Topology
| Namespace | Simulated Role | Interface | IP Address / CIDR | Default Gateway |
| :--- | :--- | :--- | :--- | :--- |
| `hr-pc` | HR Workstation (VLAN 10) | `veth-hr` | `10.10.10.50/24` | `10.10.10.1` |
| `fin-pc` | Finance Workstation (VLAN 20) | `veth-fin` | `10.10.20.50/24` | `10.10.20.1` |
| `srv-core` | Core Server (VLAN 40) | `veth-srv` | `10.10.40.10/24` | `10.10.40.1` |
| `nt-router` | Edge Router & Firewall | `veth-r-hr` / `veth-r-fin` / `veth-r-srv` | `.10.1`, `.20.1`, `.40.1` (`/24`) | Connected Routes |

## 3. Verified Connectivity & Isolation Test Results

### A. Layer 2 (ARP / MAC) & Local Gateway Verification
- **Command:** `sudo ip netns exec hr-pc ping -c 3 10.10.10.1 && sudo ip netns exec hr-pc ip neigh show`
- **Observed Result:** `3 transmitted, 3 received, 0% packet loss`, `ttl=64`, avg RTT `0.072 ms`.
- **ARP Cache Populated On-Demand:** `10.10.10.1 dev veth-hr lladdr f6:df:84:50:8c:96 REACHABLE` (empty prior to ping).

### B. Inter-VLAN Routing (Pre-Firewall Baseline)
- **Kernel Routing Enabled:** `net.ipv4.ip_forward = 1` on `nt-router`.
- `fin-pc` (`10.10.20.50`) to `srv-core` (`10.10.40.10`): **0% packet loss**, `ttl=63` (proving 1 router hop).
- `hr-pc` (`10.10.10.50`) to `fin-pc` (`10.10.20.50`): **0% packet loss**, `ttl=63` — confirmed lateral exposure before firewall enforcement.

### C. Stateful Default-Deny Firewall Enforcement (`ADR-04`)
Applied on `nt-router` (`FORWARD` chain policy set to `DROP`):
1. `ACCEPT` `ctstate RELATED,ESTABLISHED` (stateful return traffic)
2. `ACCEPT` `10.10.10.0/24` to `10.10.40.10` (HR to Core Server)
3. `ACCEPT` `10.10.20.0/24` to `10.10.40.10` (Finance to Core Server)

| Test Path | Expected | Verified Result | Firewall / Capture Evidence |
| :--- | :---: | :---: | :--- |
| `hr-pc` to `srv-core` (`10.10.40.10`) | ALLOW | **PASS (0% loss, ttl=63)** | Rule 2 (1 NEW pkt) + Rule 1 (ESTABLISHED) |
| `fin-pc` to `srv-core` (`10.10.40.10`) | ALLOW | **PASS (0% loss, ttl=63)** | Rule 3 (1 NEW pkt) + Rule 1 (ESTABLISHED) |
| `hr-pc` to `fin-pc` (`10.10.20.50`) | BLOCK | **BLOCKED (100% loss)** | `Chain FORWARD (policy DROP 8 packets)` |
| `fin-pc` to `hr-pc` (`10.10.10.50`) | BLOCK | **BLOCKED (100% loss)** | `Chain FORWARD (policy DROP 8 packets)` |

### D. Live Packet Inspection (`tcpdump`)
- **Allowed Path (`veth-r-hr`):** Captured `4 packets` (`ICMP echo request` & `reply`). Confirmed Layer 2 hop-by-hop MAC (`1e:ac:df:90:61:2a` to router `f6:df:84:50:8c:96`) with end-to-end Layer 3 IP (`10.10.10.50` to `10.10.40.10`).
- **Blocked Path (`veth-r-fin`):** Captured **`0 packets`** during blocked HR-to-Finance ping attempts (`timeout 4` exit 124), proving packets are dropped inside `nt-router` before exiting toward the Finance segment.

## 4. Verification Status
- **Module 02 Lab Status:** Verified
