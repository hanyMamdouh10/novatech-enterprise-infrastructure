# Module 03 — KVM Virtualization & RHEL 10 Core Server Deployment

## 1. Environment & Host Readiness
- **Hypervisor:** QEMU/KVM + libvirt on Ubuntu 26.04 (Intel VT-x enabled)
- **Virtual Network:** `novatech-srv` (`virbr-nt40`, `10.10.40.1/24`, NAT, Static-only)
- **ISO Media:** `rhel-10.0-x86_64-dvd.iso` (SHA256 verified: `edce2dd6...a19608`)

## 2. Core Server Specification (`nt-core-01`)
- **OS:** Red Hat Enterprise Linux 10.0 (Minimal Install)
- **Hostname:** `nt-core-01.novatech.local`
- **Network:** `enp1s0` — Static IP `10.10.40.10/24`, Gateway `10.10.40.1`, DNS `8.8.8.8, 1.1.1.1`
- **Admin User:** `ntadmin` (member of `wheel`, `root` account disabled)
- **Golden Snapshot:** `clean-rhel10-base` (taken in `shutoff` state)

## 3. Baseline Security Hardening
- **SSH:** Key-based authentication only (`ed25519` — `~/.ssh/id_novatech`)
- **Hardening Drop-in:** `/etc/ssh/sshd_config.d/99-novatech-hardening.conf` (`PermitRootLogin no`, `PasswordAuthentication no`, `KbdInteractiveAuthentication no`)
- **Verification:** `ssh -o PubkeyAuthentication=no ntadmin@10.10.40.10` returned `Permission denied (publickey)`
- **Host Security:** SELinux `Enforcing`, `firewalld` active (`public` zone)

## 4. Storage & LVM Configuration (`/dev/vdb`)
- **Virtual Disk:** 10 GiB VirtIO (`nt-core-01-data.qcow2` attached as `/dev/vdb`)
- **Volume Group:** `vg_novatech` (9 GiB allocated, 1 GiB free for online expansion)
- **Logical Volumes (`XFS` mounted via UUID in `/etc/fstab`):**
  - `/dev/vg_novatech/lv_hr` (3.0 GiB) -> `/srv/novatech/hr`
  - `/dev/vg_novatech/lv_finance` (3.0 GiB) -> `/srv/novatech/finance`
  - `/dev/vg_novatech/lv_shared` (3.0 GiB) -> `/srv/novatech/shared`
