# CIS Control 5: Account Management
## Safeguard 5.6: Centralize Account Management (Architecture & Verification Specification)

This folder contains the complete operational implementation for **CIS Safeguard 5.6** (*Centralize Account Management through a Directory Service or Identity Provider*).

---

## 1. Executive Summary & Architecture Context

> *"Centralize account management through a directory service or identity provider."*

Appraiso’s cloud footprint spans **Google Cloud Platform (GCP)**, **Cloud SQL**, **Identity Platform / Firebase**, and **Microsoft Entra ID**.

To provide defense-in-depth and avoid mixing internal administrative credentials with customer credentials, Appraiso employs a **Dual-Directory Centralization Model**:
1. **Authoritative Workforce IdP (Flow 1):** Microsoft Entra ID (managed by MSXI Corporate IT).
2. **Authoritative Application IdP (Flow 2):** Google Cloud Identity Platform & Firebase Authentication.
3. **Cross-Directory Governance Bridge:** Continuous automated reconciliation linking both flows to [`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`](../CIS_5.1/CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv).

---

## 2. Directory Separation & Federation Matrix

| Directory Domain | Authoritative IdP | Target Platforms | Enforced Security Controls |
|:---|:---|:---|:---|
| **Flow 1: Workforce** | **Microsoft Entra ID** | • GCP Console<br>• Terraform CI/CD<br>• Corporate Email & Tools | • Hardware/Software MFA<br>• Conditional Access Policies<br>• Centralized Password Complexity |
| **Flow 2: Application** | **Identity Platform / Firebase** | • Appraiso Web App<br>• Mobile Clients<br>• Tenant Admin Portals | • Breached Password Detection<br>• Salted Password Hashing<br>• Ephemeral JWT Session Tokens |
| **Database Tier** | **Cloud SQL (IAM Auth)** | • Microsoft SQL Server | • Runtime SA credentials in Secret Manager<br>• Zero interactive developer passwords |

---

## 3. The Centralized Offboarding Guarantee

One of the primary concerns of an auditor under CIS 5.6 is:
> *"When an employee or contractor departs, how do you ensure their access is revoked across all target platforms?"*

### Appraiso's Offboarding Workflow:
1. **Single Point of Disablement:** Corporate IT disables the user's primary identity in Microsoft Entra ID.
2. **Immediate Token Invalidation:** Single Sign-On (SSO) session tokens expire, immediately terminating access to Google Cloud and corporate resources.
3. **Automated Reconciliation Audit:** The quarterly Python engine (`sync_msxi_api_and_reconcile.py`) flags any lingering database users or cloud IAM bindings that no longer exist in the active Entra ID directory.
4. **Controlled Revocation:** Offboarding approval emails are auto-drafted for the Lead DBA and Cloud Lead to execute clean database user drops.

---

## 4. Verification Evidence & File Index

| File | Purpose |
|:---|:---|
| [START_HERE.md](./START_HERE.md) | Beginner-friendly master guide and cheat sheet |
| [CIS_5.6_CENTRALIZED_IDENTITY_POLICY.md](./CIS_5.6_CENTRALIZED_IDENTITY_POLICY.md) | Formal enterprise standard (`SEC-POL-CIS-5.6`) |
| [CIS_5.6_CENTRALIZED_IDENTITY_EVIDENCE.csv](./CIS_5.6_CENTRALIZED_IDENTITY_EVIDENCE.csv) | Control findings and compliance matrix |
| [CENTRALIZED_IDENTITY_AUDIT_REPORT_2026-11-06.txt](./CENTRALIZED_IDENTITY_AUDIT_REPORT_2026-11-06.txt) | Formal signed audit report |
| [scripts/verify_centralized_identity.ps1](./scripts/verify_centralized_identity.ps1) | 1-Click PowerShell auditor |
| [scripts/verify_centralized_identity.py](./scripts/verify_centralized_identity.py) | Python live cross-directory verification engine |
