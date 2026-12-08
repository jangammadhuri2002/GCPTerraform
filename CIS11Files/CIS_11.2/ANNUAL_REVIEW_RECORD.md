# CIS Safeguard 11.2: Annual Policy Review & Change Control Record

This document records the formal reviews, schedule verifications, and leadership approvals for the **Appraiso Automated Backup Policy & SOP (`POL-SEC-CIS-11.2`)** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.2)**.

---

## 1. Governance Mandate

> **CIS Safeguard 11.2 Requirement:**  
> *"Perform automated backups of in-scope enterprise assets. Run backups on a predefined schedule, at a minimum of weekly, or more frequently based on the sensitivity of the data."*

### Mandatory Review Triggers:
1. **Annual Scheduled Review:** Every 12 months from the active ratification date.
2. **Infrastructure / Asset Onboarding:** Onboarding any new database engine, vector store, or persistent storage bucket.
3. **Backup Failure or SLA Anomaly:** Any alert indicating automated backup failure or missing scheduled run.
4. **Data Sensitivity Classification Changes:** Any promotion of internal assets to confidential or PII tiers requiring higher backup frequencies.

---

## 2. Review History & Sign-Off Log

| Review Cycle | Review Date | Review Type | Changes / Amendments Made | Reviewed By | Approved By | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Cycle 1 (Initial Baseline)** | **November 13, 2026** | **Initial Baseline & CIS 11.2 Alignment** | Established `POL-SEC-CIS-11.2`; defined predefined automated backup schedules (Daily 02:00 UTC for Cloud SQL & Qdrant; Real-Time Continuous for GCS & Secrets); created Method A Day-1 Terraform templates; established Cloud Monitoring backup failure alert rules; mapped 16 asset categories. | Cloud Security Engineering Lead | Head of Information Security & Compliance | **APPROVED & ACTIVE** |
| **Cycle 2 (Next Annual)** | *Scheduled: Nov 2027* | Annual Periodic | *Pending Next Annual Cycle* | Cloud Security Lead | CISO / Head of InfoSec | *Upcoming* |

---

## 3. Formal Approval Certificate (Cycle 1 - 2026)

```text
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 APPRAISO AUTOMATED BACKUP POLICY APPROVAL CERTIFICATE       │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  Document: Appraiso Automated Backup Policy & SOP (POL-SEC-CIS-11.2)        │
  │  Scope: All GCP Projects (newaiproject-510015, NPD, QA, PROD), Cloud SQL,   │
  │         GCS Buckets, Qdrant Vector DB, Secret Manager, and Terraform State  │
  │                                                                             │
  │  "I have reviewed the Appraiso Automated Backup Policy, the Predefined      │
  │   Schedule & Frequency Matrix, and the Method A Day-1 Terraform templates.  │
  │   I confirm all in-scope assets have automated backup mechanisms running    │
  │   at or exceeding CIS 11.2 minimum weekly frequency standards."             │
  │                                                                             │
  │  Reviewed by: Cloud Security Engineering Lead                               │
  │  Date:        November 13, 2026                                             │
  │  Approved by: Head of Information Security & Compliance                     │
  │  Date:        November 13, 2026                                             │
  │                                                                             │
  │  STATUS: COMPLIANT & FULLY RATIFIED                                         │
  └─────────────────────────────────────────────────────────────────────────────┘
```
