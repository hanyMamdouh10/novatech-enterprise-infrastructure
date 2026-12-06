# Business Requirements Document (BRD) — NovaTech Solutions

## 1. Document Control
- **Project:** NOVATECH — Enterprise IT Infrastructure Design & Implementation
- **Document Status:** Approved (Baseline)
- **Company Profile:** ~30 Employees (Single Main Office, Future Branch Expansion Planned)
- **Departments:** HR, Finance, IT

## 2. Business Objectives
NovaTech Solutions requires a reliable, secure, and scalable on-premises IT infrastructure to support daily operations across three departments while maintaining strict network isolation, role-based access control, operational visibility, automation, and disaster recovery readiness.

## 3. Core Business Requirements
| ID | Category | Business Requirement | Priority |
| :--- | :--- | :--- | :---: |
| **BR-01** | Connectivity | All ~30 employees must have reliable internal network connectivity and automated IP assignment. | High |
| **BR-02** | Segmentation | Each department (HR, Finance, IT) must operate in an isolated logical network to limit lateral access. | High |
| **BR-03** | Access Control | Employees must access only resources authorized for their department (least privilege). | High |
| **BR-04** | Core Services | Internal servers must reliably provide name resolution, web portal access, and departmental file sharing. | High |
| **BR-05** | Availability | Core network and server services must remain consistently available with minimal operational downtime. | High |
| **BR-06** | Secure Admin | IT administrators must manage servers securely with hardened remote access and auditability. | High |
| **BR-07** | Visibility | Infrastructure health, resource utilization, and service status must be monitored centrally with alerts. | Medium |
| **BR-08** | Efficiency | Repetitive server provisioning, security, and health tasks should be automated to reduce human error. | Medium |
| **BR-09** | Resilience | Critical departmental data and server configurations must be backed up and tested for recovery. | High |
| **BR-10** | Scalability | Network addressing and architecture must support a future second branch and hybrid cloud (AWS) expansion. | Medium |

## 4. Business Constraints
- **Budget:** Use open-source, free-tier, or official developer-licensed enterprise software (no paid hardware/licenses).
- **Governance:** All architectural compromises made for the lab environment must be explicitly separated from production standards.
