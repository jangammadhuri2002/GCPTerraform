# Enterprise Security Policy: Service Account Governance & Key Management
**Document ID:** SEC-POL-CIS-5.5  
**CIS Control:** Control 5: Account Management (Safeguard 5.5)  
**Effective Date:** 2026-11-05  
**Review Frequency:** Annual / Quarterly Reconciliation  
**Classification:** Internal Confirmed Security Standard  

---

## 1. Objective & Purpose
This policy establishes mandatory operational rules for the creation, lifecycle management, privilege scoping, and cryptographic key hygiene of all machine identities (Service Accounts) across Appraiso cloud platforms.

## 2. Policy Statements

### 2.1 Mandatory Inventory Registration
Every service account created in Google Cloud Platform (GCP) or federated cloud systems must be logged in the centralized inventory register (`CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv`) with the following mandatory attributes:
1. Unique Principal Email / Account ID.
2. Display Name and Detailed Workload Purpose.
3. Designated Human Custodian / Technical Owner Team.
4. Assigned IAM Roles and Justification.
5. Key Management Architecture (System vs User-Managed).

### 2.2 Strict Prohibition of User-Managed Private Keys
1. **Zero User-Managed Keys Rule:** Development and operations teams are strictly prohibited from generating, downloading, or storing unencrypted `.json` service account private keys on local workstations, repository commits, or shared drives.
2. **Mandatory Alternatives:**
   * Internal cloud workloads must use Google-managed runtime identities and Google-managed auto-rotating certificates (`SYSTEM_MANAGED`).
   * External pipelines (e.g. GitHub Actions) must authenticate via **Workload Identity Federation (OIDC)** rather than long-lived private key files.
3. **Emergency Exception Procedure:** In the rare event that an external vendor integration requires a static key, it must be approved by the CISO, stored in Google Secret Manager, and mandatorily rotated every **90 days**.

### 2.3 Default Compute Engine Service Account Restriction
1. The default Google-generated Compute Engine service account (`[PROJECT_NUMBER]-compute@developer.gserviceaccount.com`) is granted primitive `roles/editor` by default.
2. **Policy Standard:** Production workloads (Cloud Run, GKE, App Engine) must **never** inherit the default compute service account. Workloads must execute under dedicated custom service accounts scoped strictly to the minimal permissions required.

### 2.4 Quarterly Reconciliation & Dormancy Disablement
1. Service accounts with zero API activity or authentication calls for **90 consecutive days** shall be flagged for decommissioning.
2. Unused accounts must be disabled for 30 days prior to permanent deletion to ensure no hidden service dependencies are disrupted.

---

## 3. Policy Approval & Governance Sign-Off

| Role | Name | Signature | Date |
|:---|:---|:---|:---|
| **Cloud Security Lead** | Preeti Boddeti | ___________________________ | 2026-11-05 |
| **Lead DevOps Engineer** | Appraiso Platform Lead | ___________________________ | 2026-11-05 |
| **Compliance Officer** | CIS Audit Lead | ___________________________ | 2026-11-05 |
