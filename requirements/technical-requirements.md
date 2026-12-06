# Technical Requirements Document (TRD) — NovaTech Solutions

## 1. Traceability Matrix (Business to Technical Mapping)
| Tech ID | Maps To | Technical Requirement | Planned Technology / Mechanism | Status |
| :--- | :---: | :--- | :--- | :---: |
| **TR-01** | BR-01 | Structured IPv4/CIDR plan with automated lease allocation and internal name resolution. | RFC 1918 (`10.10.0.0/16`), DHCP, Internal DNS | Planned |
| **TR-02** | BR-02 | Layer 2/3 segmentation isolating HR, Finance, IT, and Core Servers with explicit traffic filtering. | VLANs (10, 20, 30, 40, 50), Inter-VLAN Routing, Firewall/ACLs | Planned |
| **TR-03** | BR-03 | Role-based access control for OS administration and departmental file shares. | Linux Users/Groups, POSIX Permissions, ACLs, Sudo, Samba/NFS | Planned |
| **TR-04** | BR-04 | Dedicated RHEL-based infrastructure services with flexible logical disk management. | RHEL Minimal, LVM, Systemd, Nginx/Apache, DNS, DHCP, File Server | Planned |
| **TR-05** | BR-05 | Persistent service management, clean static networking, and controlled change snapshots. | Systemd units, `nmcli`, KVM Snapshots | Planned |
| **TR-06** | BR-06 | Defense-in-depth server hardening and restricted administrative entry from IT network only. | SSH Key-Auth, `firewalld`, SELinux (Enforcing), `auditd`, PAM | Planned |
| **TR-07** | BR-07 | Centralized metrics collection (CPU, RAM, Disk, Network, Services) and threshold alerting. | Prometheus + Node Exporter + Grafana (or Zabbix) | Planned |
| **TR-08** | BR-08 | Automated health checks and idempotent configuration management from a control node. | Bash Scripts, Ansible Playbooks, RHEL System Roles | Planned |
| **TR-09** | BR-09 | Scheduled encrypted incremental backups with rotation and verified restore drills (RPO/RTO). | `rsync` over SSH, `cron`, Restore Verification Drills | Planned |
| **TR-10** | BR-10 | Non-overlapping IP supernetting to allow future branch routing and AWS VPC Site-to-Site VPN. | `10.10.0.0/16` (HQ), `10.20.0.0/16` (Branch 2), `10.30.0.0/16` (AWS) | Planned |

## 2. Verified Lab Host Hardware Capacity
Audited on host workstation (`Dell Latitude 5490` running `Ubuntu Linux 26.04`):
- **CPU:** Intel Core i7-8650U @ 1.90GHz (8 Logical CPUs) — **Hardware Virtualization (`VT-x`): Verified Enabled**
- **RAM:** 14 GiB Total | 8.4 GiB Used | 5.3 GiB Buff/Cache | **6.6 GiB Available** | 4.0 GiB Swap (120 MiB Used)
- **Storage:** `/dev/sda2` (`ext4`) — 233 GiB Total | 140 GiB Used (64%) | **82 GiB Available**
- **Approved Hypervisor:** KVM / QEMU + `virt-manager` (Native Linux kernel virtualization)
- **OS Licensing:** Active official **Red Hat Developer Subscription**

## 3. Planned Virtual Machine Resource Allocation (Lab Environment)
| Hostname | OS | Roles | vCPU | RAM | Disk (Thin) |
| :--- | :--- | :--- | :---: | :---: | :--- |
| `nt-core-01` | RHEL Minimal | DNS, DHCP, Web, File Server, LVM Lab | 2 | 2 GB | 20 GB OS + 5 GB Data |
| `nt-ops-01` | RHEL Minimal | Monitoring Server, Backup Target | 2 | 2 GB | 25 GB |
| `nt-client-01` | Lightweight Linux | Departmental Client Simulation & Testing | 1 | 512 MB - 1 GB | 10 GB |
| **Host Node** | Ubuntu 26.04 | KVM Host, Ansible Control Node, Git | Host | Remaining | Host SSD |

## 4. Production vs. Learning Lab Trade-offs
- **Service Consolidation:** In production, DNS/DHCP, Web (DMZ), and File Services run on separate servers to minimize blast radius and eliminate single points of failure. In this lab, `nt-core-01` consolidates core services to stay safely within the 6.6 GiB available RAM envelope.
- **Backup Isolation:** In production, backup storage is isolated off-site or air-gapped from the monitoring server. In this lab, `nt-ops-01` separates backup targets from `nt-core-01` with dedicated storage and permissions.
