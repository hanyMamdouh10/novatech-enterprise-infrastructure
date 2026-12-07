# Module 05 — Infrastructure Security & Hardening Baseline (`nt-core-01`)

## 1. Identity & SSH Hardening (`/etc/ssh/sshd_config.d/99-novatech-hardening.conf`)
- **Authentication:** `ed25519` public-key authentication only (`PasswordAuthentication no`, `PermitRootLogin no`)
- **Brute-Force Protection (`/etc/security/faillock.conf`):** Account lockout after `5` failed attempts for `600` seconds (`even_deny_root` enabled)

## 2. Mandatory Access Control (`SELinux Enforcing`)
- **Web Portal (`/srv/novatech/www`):** Isolated with `httpd_sys_content_t`
- **Departmental Shares (`/srv/novatech/(hr|finance|shared)`):** Labeled `samba_share_t` with `nfs_export_all_rw` enabled
- **TLS Certificates (`/etc/pki/tls/novatech`):** Labeled `cert_t`

## 3. Network Segmentation & Perimeter Filtering (`firewalld`)
- **Public Services:** `http`, `https`, `dhcp` (`cockpit` removed to reduce attack surface)
- **Restricted Services (`10.10.0.0/16` via Rich Rules):** `ssh`, `dns`, `samba`, `nfs`, `rpc-bind`, `mountd`

## 4. Transport Layer Encryption (`Nginx TLS`)
- **Certificate:** Self-signed `ECDSA P-256` with SANs (`portal.novatech.local`, `nt-core-01.novatech.local`, `10.10.40.10`)
- **Enforcement:** Automatic HTTP (`80`) to HTTPS (`443`) `301` redirect using `TLSv1.2` and `TLSv1.3`

## 5. Kernel Auditing (`auditd`)
- **Rule Set (`/etc/audit/rules.d/novatech-security.rules`):** Write/attribute watches on `/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/ssh/sshd_config*`, and `/srv/novatech/finance`
