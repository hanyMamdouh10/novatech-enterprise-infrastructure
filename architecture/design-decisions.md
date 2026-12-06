# Architecture Design Decisions — NovaTech Solutions

## ADR-01: IPv4 Addressing Supernet (`10.10.0.0/16`)
- **Decision:** Use `10.10.0.0/16` for HQ, reserving `10.20.0.0/16` for a second branch and `10.30.0.0/16` for an AWS VPC.
- **Rationale:** Avoids overlap with home router subnets (`192.168.x.x`), Docker default bridges (`172.17.0.0/16`), and AWS default VPCs (`172.31.0.0/16`), while enabling clean octet-based VLAN mapping (`10.10.<VLAN>.0/24`) and simple route summarization.
- **Trade-off:** Uses larger `/24` blocks per VLAN than strictly needed for ~30 employees, trading address conservation for operational clarity and growth headroom.

## ADR-02: Virtualization Hypervisor (`KVM / QEMU + virt-manager`)
- **Decision:** Use KVM/QEMU with `virt-manager` on the Ubuntu 26.04 host (`i7-8650U`, 8 CPUs, `VT-x` enabled, `6.6 GiB` available RAM, `82 GiB` free disk).
- **Rationale:** Native Linux kernel integration delivers strong performance with lower overhead than Type-2 desktop hypervisors and aligns closely with RHEL and cloud infrastructure internals.
- **Trade-off:** Requires Linux-specific virtual networking/storage familiarity compared to a GUI-centric desktop hypervisor.

## ADR-03: Lab Service Consolidation vs. Production Separation
- **Decision:** Consolidate core services on `nt-core-01` (`10.10.40.10`) and monitoring/backup targets on `nt-ops-01` (`10.10.40.20`) in the lab environment, using thin-provisioned (`qcow2`) disks and snapshots.
- **Rationale:** Fits safely inside the `6.6 GiB` available RAM budget on the host laptop while preserving real RHEL configuration, firewall, and SELinux behavior.
- **Trade-off (Lab vs. Production):** Increases Single Point of Failure (SPOF) and Blast Radius in the lab compared to dedicated servers and isolated off-site/air-gapped backups in production. Explicitly documented so lab compromises are never mistaken for production standards.

## ADR-04: Default-Deny Inter-VLAN Segmentation
- **Decision:** Isolate departments across VLANs (10, 20, 30, 40, 50) with a default-deny inter-VLAN policy and explicit allow rules.
- **Rationale:** Enforces least privilege (`BR-02`, `BR-03`, `BR-06`) and prevents lateral movement between HR and Finance.
- **Trade-off:** Adds routing and firewall rule maintenance overhead whenever a legitimate cross-VLAN flow is introduced.
