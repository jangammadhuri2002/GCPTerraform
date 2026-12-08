# CIS Safeguard 11.3: Annual Policy Review & Change Control Record

This document records the formal reviews, cryptographic security validations, and executive approvals for the **Appraiso Backup Data Protection Policy & SOP (`POL-SEC-CIS-11.3`)** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.3)**.

---

## 1. Governance Mandate

> **CIS Safeguard 11.3 Requirement:**  
> *"Protect recovery data with controls equivalent to or stronger than the original data. This includes controls like encryption, data integrity checks, and access controls."*

### Mandatory Review Triggers:
1. **Annual Scheduled Review:** Every 12 months from the active ratification date.
2. **Key Management or KMS Rotation Changes:** Updates to Cloud KMS keys, HSM policies, or cryptographic algorithms.
3. **IAM Boundary & Role Refactoring:** Changes to application runtime service accounts or deployment pipeline privileges.
4. **New Backup Storage Targets:** Onboarding new cross-region or isolated backup destinations.

---

## 2. Review History & Sign-Off Log

| Review Cycle | Review Date | Review Type | Changes / Amendments Made | Reviewed By | Approved By | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Cycle 1 (Initial Baseline)** | **November 13, 2026** | **Initial Baseline & CIS 11.3 Alignment** | Established `POL-SEC-CIS-11.3`; defined FIPS 140-2 AES-256 encryption at rest; enforced TLS 1.2+ & SSL ENCRYPTED_ONLY in transit; restricted runtime service account IAM permissions (zero delete/admin rights on backups); mandated PAP=enforced and UBLA=true on all backup buckets; created Method A Day-1 protection templates. | Cloud Security Engineering Lead | Head of Information Security & Compliance | **APPROVED & ACTIVE** |
| **Cycle 2 (Next Annual)** | *Scheduled: Nov 2027* | Annual Periodic | *Pending Next Annual Cycle* | Cloud Security Lead | CISO / Head of InfoSec | *Upcoming* |

---

## 3. Formal Approval Certificate (Cycle 1 - 2026)

```text
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 APPRAISO BACKUP DATA PROTECTION APPROVAL CERTIFICATE        │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  Document: Appraiso Backup Data Protection Policy & SOP (POL-SEC-CIS-11.3)  │
  │  Scope: All GCP Projects (newaiproject-510015, NPD, QA, PROD), Cloud SQL,   │
  │         GCS Buckets, Qdrant Vector DB, Secret Manager, and Recovery Vault   │
  │                                                                             │
  │  "I have reviewed the Appraiso Backup Data Protection Policy, the Backup    │
  │   Protection Matrix (Encryption, IAM Separation of Duties, PAP/UBLA, and    │
  │   Integrity Controls), and the Method A Day-1 Terraform templates.          │
  │   I confirm recovery data is protected with controls equivalent to or       │
  │   stronger than live production systems, fulfilling CIS Control 11.3."      │
  │                                                                             │
  │  Reviewed by: Cloud Security Engineering Lead                               │
  │  Date:        November 13, 2026                                             │
  │  Approved by: Head of Information Security & Compliance                     │
  │  Date:        November 13, 2026                                             │
  │                                                                             │
  │  STATUS: COMPLIANT & FULLY RATIFIED                                         │
  └─────────────────────────────────────────────────────────────────────────────┘
```
