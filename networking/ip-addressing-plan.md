# IP Addressing Plan — NovaTech Solutions

## 1. Supernet Allocation Strategy (Cloud & Expansion Ready)
Using RFC 1918 private addressing designed to avoid overlap with home VPNs (`192.168.x.x`), Docker (`172.17.0.0/16`), and AWS Default VPCs (`172.31.0.0/16`):

| Site / Environment | Supernet (CIDR) | Purpose | Status |
| :--- | :--- | :--- | :---: |
| **Main Office (HQ)** | `10.10.0.0/16` | Primary on-premises office (30 employees) | Active Design |
| **Branch Office 2** | `10.20.0.0/16` | Reserved for future physical branch expansion | Reserved |
| **AWS Cloud VPC** | `10.30.0.0/16` | Reserved for future Hybrid Cloud / Site-to-Site VPN | Reserved |

## 2. HQ Subnet Allocation (`10.10.0.0/16`)
| VLAN ID | Department / Role | Subnet (CIDR) | Subnet Mask | Default Gateway | Static Range | DHCP Pool |
| :---: | :--- | :--- | :--- | :--- | :--- | :--- |
| **10** | HR | `10.10.10.0/24` | `255.255.255.0` | `10.10.10.1` | `.2` - `.49` | `.50` - `.200` |
| **20** | Finance | `10.10.20.0/24` | `255.255.255.0` | `10.10.20.1` | `.2` - `.49` | `.50` - `.200` |
| **30** | IT / Management | `10.10.30.0/24` | `255.255.255.0` | `10.10.30.1` | `.2` - `.49` | `.50` - `.200` |
| **40** | Core Servers | `10.10.40.0/24` | `255.255.255.0` | `10.10.40.1` | `.2` - `.254` | None (Static Only) |
| **50** | DMZ / Web (Prod Design) | `10.10.50.0/24` | `255.255.255.0` | `10.10.50.1` | `.2` - `.254` | None (Static Only) |

## 3. Core Server Static IP Assignments (VLAN 40)
| Hostname | IP Address | FQDN | Assigned Roles | Status |
| :--- | :--- | :--- | :--- | :---: |
| `nt-core-01` | `10.10.40.10` | `nt-core-01.novatech.local` | DNS, DHCP, Web Server, File Server (Samba/NFS) | Planned |
| `nt-ops-01` | `10.10.40.20` | `nt-ops-01.novatech.local` | Monitoring Server, Backup Target | Planned |
| `nt-client-01` | Dynamic / Test | `nt-client-01.novatech.local` | Departmental Client Simulation (HR/Finance/IT) | Planned |
