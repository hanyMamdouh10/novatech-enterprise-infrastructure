# High-Level Architecture & Network Topology — NovaTech Solutions

## 1. Architectural Overview
The NovaTech infrastructure follows a segmented, defense-in-depth enterprise design built on the `10.10.0.0/16` supernet. Departmental endpoints are isolated at Layer 2 using VLANs, while Layer 3 routing and default-deny access policies are enforced centrally at the Edge Router/Firewall.

## 2. Logical Network Topology (Production Blueprint)
```mermaid
flowchart TD
    INET((Internet / WAN)) --- FW[Edge Router & Firewall\nNAT + Inter-VLAN Routing\nDefault-Deny Policy]

    FW ---|Future Site-to-Site VPN| BR2[Branch Office 2\n10.20.0.0/16 - Reserved]
    FW ---|Future Site-to-Site VPN| AWS[AWS Cloud VPC\n10.30.0.0/16 - Reserved]

    FW ===|802.1Q Trunk\nNative VLAN 99| SW[Core Managed Switch]

    SW --- V10[VLAN 10: HR\n10.10.10.0/24\nGW: .1]
    SW --- V20[VLAN 20: Finance\n10.10.20.0/24\nGW: .1]
    SW --- V30[VLAN 30: IT / Mgmt\n10.10.30.0/24\nGW: .1\nSSH & Ansible Allowed]
    SW --- V40[VLAN 40: Core Servers\n10.10.40.0/24\nGW: .1 - Static Only]
    SW -.-> V50[VLAN 50: DMZ Web\n10.10.50.0/24\nProduction Blueprint]

    V40 --- CORE[nt-core-01\n10.10.40.10\nDNS, DHCP, Web, File]
    V40 --- OPS[nt-ops-01\n10.10.40.20\nMonitoring & Backup Target]
```

## 3. Lab Host-to-Architecture Mapping (Dell Latitude 5490 / Ubuntu 26.04)
| Logical Component | Production Deployment | Learning Lab Implementation |
| :--- | :--- | :--- |
| **Workstation / Ansible Node** | Dedicated IT Admin Jump Host (VLAN 30) | Ubuntu 26.04 Host OS (`KVM` + `Ansible` + `Git`) |
| **Inter-VLAN Routing & ACLs** | Hardware L3 Switch / Firewall Appliance | Linux Network Namespaces + `iptables`/`nftables` + Packet Tracer |
| **Core Services (`nt-core-01`)** | Separate DNS, DHCP, File, and DMZ Web Servers | 1 RHEL Minimal KVM VM (`2 vCPU`, `2 GB RAM`, `20+5 GB Thin`) |
| **Ops & Backup (`nt-ops-01`)** | Dedicated Monitoring + Off-site Backup Server | 1 RHEL Minimal KVM VM (`2 vCPU`, `2 GB RAM`, `25 GB Thin`) |
| **Departmental Client** | Physical HR / Finance / IT PCs | 1 Lightweight Linux VM (`1 vCPU`, `512 MB - 1 GB RAM`, `10 GB Thin`) |

## 4. Key Traffic Flows
1. **HR & Finance to Core Services:** Permitted strictly to `10.10.40.10` on DNS (53), DHCP (67/68), HTTP/S (80/443), and SMB/NFS (445/2049).
2. **HR to Finance (Lateral):** Explicitly **DENIED** in both directions at the router/firewall.
3. **IT Management to Servers:** Permitted from VLAN 30 to VLAN 40 on SSH (22) and Monitoring ports (3000/9090).
4. **Ops to Core:** `nt-ops-01` scrapes metrics (9100) and pulls encrypted `rsync` backups over SSH (22) from `nt-core-01`.
