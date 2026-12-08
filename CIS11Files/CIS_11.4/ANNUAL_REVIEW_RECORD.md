# CIS Safeguard 11.4: Annual Policy Review & Change Control Record

This document records the formal reviews, isolated vault validations, and executive approvals for the **Appraiso Isolated Instance of Recovery Data Policy & SOP (`POL-SEC-CIS-11.4`)** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.4)**.

---

## 1. Governance Mandate

> **CIS Safeguard 11.4 Requirement:**  
> *"Establish and maintain an isolated instance of recovery data, such as offline, at an offsite location, or in a cloud storage service with an isolated access profile."*

### Mandatory Review Triggers:
1. **Annual Scheduled Review:** Every 12 months from the active ratification date.
2. **Architecture Transition Events:** Completion of the Qdrant replacement and adoption of a new managed vector search service.
3. **Cross-Project / Vault IAM Changes:** Modifications to the isolated recovery vault access profile or Disaster Recovery Lead assignments.
4. **Retention Period or WORM Lock Adjustments:** Changes to compliance retention durations.

---

## 2. Review History & Sign-Off Log

| Review Cycle | Review Date | Review Type | Changes / Amendments Made | Reviewed By | Approved By | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Cycle 1 (Initial Baseline)** | **November 13, 2026** | **Initial Baseline & CIS 11.4 Alignment** | Established `POL-SEC-CIS-11.4`; formulated Dual-Layer Isolation Architecture (Isolated Recovery Vault + GCS Object Retention Lock WORM); enforced zero-access profile for production runtime SAs; mapped critical assets (Cloud SQL, Signed PDFs, Evidence); formally noted Qdrant VM as paused/in migration to managed vector service; created Method A Day-1 templates. | Cloud Security Engineering Lead | Head of Information Security & Compliance | **APPROVED & ACTIVE** |
| **Cycle 2 (Next Annual)** | *Scheduled: Nov 2027* | Annual Periodic | *Pending Next Annual Cycle* | Cloud Security Lead | CISO / Head of InfoSec | *Upcoming* |

---

## 3. Formal Approval Certificate (Cycle 1 - 2026)

```text
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 APPRAISO ISOLATED RECOVERY INSTANCE APPROVAL RECORD         │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  Document: Appraiso Isolated Instance of Recovery Data Policy               │
  │            (POL-SEC-CIS-11.4)                                               │
  │  Scope: All GCP Projects (newaiproject-510015, NPD, QA, PROD), Cloud SQL,   │
  │         Signed Reports, Evidence Buckets, Secrets, and Recovery Vault       │
  │                                                                             │
  │  "I have reviewed the Appraiso Isolated Instance of Recovery Data Policy,   │
  │   the Isolated Architecture Matrix (WORM Lock, Isolated Access Profile,     │
  │   and Qdrant Migration Exclusion), and the Day-1 Terraform templates.       │
  │   I confirm that an isolated recovery instance is established, satisfying   │
  │   CIS Control 11 Safeguard 11.4."                                           │
  │                                                                             │
  │  Reviewed by: Cloud Security Engineering Lead                               │
  │  Date:        November 13, 2026                                             │
  │  Approved by: Head of Information Security & Compliance                     │
  │  Date:        November 13, 2026                                             │
  │                                                                             │
  │  STATUS: COMPLIANT & FULLY RATIFIED                                         │
  └─────────────────────────────────────────────────────────────────────────────┘
```
