# Module 04 — Enterprise Network Services (DNS, DHCP, Web, File)

## 1. Internal DNS (`BIND / named`)
- **Server:** `10.10.40.10` (`ns1.novatech.local`)
- **Zones:**
  - Forward: `novatech.local` (`/var/named/novatech.local.zone`) — `A` records (`ns1`, `nt-core-01`, `gw`), `CNAME` records (`portal`, `files`)
  - Reverse: `40.10.10.in-addr.arpa` (`/var/named/10.10.40.rev`) — `PTR` records (`.10`, `.1`)
- **Forwarders:** `8.8.8.8`, `1.1.1.1` (recursion restricted to `10.10.0.0/16`)

## 2. Enterprise DHCP (`ISC Kea`)
- **Service:** `kea-dhcp4` listening on `enp1s0`
- **Subnet & Pool:** `10.10.40.0/24` (`10.10.40.100 - 10.10.40.150`)
- **Pushed Options:** Router `10.10.40.1`, DNS `10.10.40.10`, Search Domain `novatech.local`

## 3. Intranet Web Portal (`Nginx`)
- **URL:** `http://portal.novatech.local` (`10.10.40.10:80`)
- **Document Root:** `/srv/novatech/www/portal` (SELinux context: `httpd_sys_content_t`)

## 4. Departmental File Services (`Samba SMB` & `NFSv4`)
- **Samba Shares (`/etc/samba/smb.conf` — `SMB2+`):**
  - `[HR]` (`/srv/novatech/hr`, `2770`, `root:hr`) — restricted to `@hr` (`hr_user1`)
  - `[Finance]` (`/srv/novatech/finance`, `2770`, `root:finance`) — restricted to `@finance` (`fin_user1`)
  - `[Shared]` (`/srv/novatech/shared`, `1777`) — accessible to `@hr`, `@finance`, `ntadmin`
- **NFS Export (`/etc/exports`):** `/srv/novatech/shared` exported to `10.10.0.0/16(rw,sync,no_subtree_check)`
- **SELinux:** `samba_share_t` applied to `/srv/novatech` shares; `nfs_export_all_rw` enabled
