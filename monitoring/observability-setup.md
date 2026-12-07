# Module 06 — Infrastructure Monitoring & Alerting (`nt-core-01`)

## 1. Historical Performance Telemetry (`sysstat / sar`)
- **Service:** `sysstat.service` enabled on RHEL 10 (`nt-core-01.novatech.local`)
- **Metrics Collected:** CPU utilization (`%user`, `%system`, `%iowait`, `%idle`), memory pressure, and block device I/O under `/var/log/sa/`

## 2. Automated Health & Threshold Alerting (`/usr/local/sbin/novatech-monitor.sh`)
- **Execution Schedule:** Triggered every 2 minutes via `novatech-monitor.timer` (`systemd` oneshot unit `novatech-monitor.service`)
- **Monitored Core Services (8):** `named`, `kea-dhcp4`, `nginx`, `smb`, `nmb`, `nfs-server`, `auditd`, `firewalld`
- **Storage Threshold Checks (`>= 80%` Warning):** `/`, `/srv/novatech/hr`, `/srv/novatech/finance`, `/srv/novatech/shared`
- **Alert Channels:**
  - Structured audit log: `/var/log/novatech-monitor.log`
  - System journal (`syslog` facility `daemon.err` / `daemon.warning`, tag `novatech-monitor`)

## 3. Live HTTPS Status Dashboard
- **Endpoint:** `https://portal.novatech.local/status.html` (auto-refresh every 60s)
- **Security:** Served over TLS 1.2/1.3 (`ECDSA P-256`) with SELinux `httpd_sys_content_t` enforcement
