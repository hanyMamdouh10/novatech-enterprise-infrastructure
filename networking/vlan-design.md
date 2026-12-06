# VLAN Design & Inter-VLAN Traffic Matrix — NovaTech Solutions

## 1. VLAN Allocation Plan
| VLAN ID | Name | Subnet (CIDR) | Switch Port Type | Security Zone | Purpose |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **10** | `HR_NET` | `10.10.10.0/24` | Access (Endpoints) | Internal - Restricted | HR employee workstations |
| **20** | `FIN_NET` | `10.10.20.0/24` | Access (Endpoints) | Internal - High Sensitivity | Finance workstations & accounting |
| **30** | `IT_MGMT` | `10.10.30.0/24` | Access (Admins) | Management | IT admins, Ansible Control Node, SSH access |
| **40** | `CORE_SRV` | `10.10.40.0/24` | Access / Virtual Bridge | Infrastructure | Core RHEL servers (`nt-core-01`, `nt-ops-01`) |
| **50** | `DMZ_WEB` | `10.10.50.0/24` | Access (Prod Design) | DMZ | Public/external-facing web tier (Production blueprint) |
| **99** | `NATIVE_TRUNK` | N/A | Trunk (`802.1Q`) | Infrastructure | Switch-to-Router / Switch-to-Switch uplinks (Unused Native VLAN) |

## 2. Inter-VLAN Security Policy (Traffic Matrix)
Default policy between VLANs is **DENY ALL** unless explicitly permitted below (Least Privilege):

| Source VLAN | Destination VLAN | Allowed Services / Ports | Action | Justification (BRD Mapping) |
| :--- | :--- | :--- | :---: | :--- |
| **VLAN 10 (HR)** | **VLAN 20 (Finance)** | Any | **DENY** | Strict departmental isolation (`BR-02`) |
| **VLAN 20 (Finance)** | **VLAN 10 (HR)** | Any | **DENY** | Strict departmental isolation (`BR-02`) |
| **VLAN 10 / 20** | **VLAN 40 (`nt-core-01`)** | DNS (53), DHCP (67/68), HTTP/S (80/443), SMB/NFS (445/2049) | **ALLOW** | Authorized internal services only (`BR-03`, `BR-04`) |
| **VLAN 10 / 20** | **VLAN 40 (Servers)** | SSH (22), Monitoring UI (3000/9090) | **DENY** | Block non-IT administrative access (`BR-06`) |
| **VLAN 30 (IT)** | **VLAN 40 (Servers)** | SSH (22), Monitoring (3000/9090), Core Services | **ALLOW** | Secure server administration & monitoring (`BR-06`, `BR-07`) |
| **VLAN 40 (`nt-ops-01`)** | **VLAN 40 (`nt-core-01`)** | Node Exporter (9100), SSH/Rsync (22) | **ALLOW** | Centralized metrics scraping & backups (`BR-07`, `BR-09`) |

## 3. Production vs. Lab Implementation Note
- **Production:** Enforced via Managed L2/L3 Switches (`802.1Q` Trunks) and a dedicated Firewall appliance.
- **Lab Environment (Module 02):** Simulated using Linux Network Namespaces, virtual bridges, and `iptables`/`nftables` forwarding rules, plus Cisco Packet Tracer for `802.1Q` Trunking CLI practice.
