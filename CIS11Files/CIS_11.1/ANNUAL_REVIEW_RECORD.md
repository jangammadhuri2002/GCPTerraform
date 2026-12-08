# CIS Safeguard 11.1: Annual Policy Review & Change Control Record

This document records the formal reviews, updates, and executive sign-offs for the **Appraiso Data Recovery Process Policy & SOP (`POL-SEC-CIS-11.1`)** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.1)**.

---

## 1. Governance Mandate

> **CIS Safeguard 11.1 Requirement:**  
> *"Establish and maintain a data recovery process. In the process, address the scope of data recovery activities, recovery prioritization, and the security of backup data. Review and update documentation annually, or when significant enterprise changes occur that could impact this Safeguard."*

### Mandatory Review Triggers:
1. **Annual Scheduled Review:** Every 12 months from the active ratification date.
2. **Infrastructure / Architecture Change:** Onboarding a new database engine, storage bucket tier, vector database, or multi-region topology.
3. **Recovery Test or Incident Findings:** Any gap identified during quarterly restore testing (CIS 11.5) or a live recovery event.
4. **Regulatory / OEM Contractual Updates:** Changes to customer SLAs, RTO/RPO commitments, or data residency mandates.

---

## 2. Review History & Sign-Off Log

| Review Cycle | Review Date | Review Type | Changes / Amendments Made | Reviewed By | Approved By | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Cycle 1 (Initial Baseline)** | **November 12, 2026** | **Initial Baseline & CIS 11.1 Alignment** | Established `POL-SEC-CIS-11.1`; mapped all Appraiso DB, GCS, Qdrant, Secret Manager, and IaC assets (`DC-01`–`DC-22`); defined Tier 0–3 restore sequence & RTO/RPO targets; documented backup security controls and verification scripts. | Cloud Security Engineering Lead | Head of Information Security & Compliance | **APPROVED & ACTIVE** |
| **Cycle 2 (Next Annual)** | *Scheduled: Nov 2027* | Annual Periodic | *Pending Next Annual Cycle* | Cloud Security Lead | CISO / Head of InfoSec | *Upcoming* |

---

## 3. Formal Approval Certificate (Cycle 1 - 2026)

```text
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 APPRAISO DATA RECOVERY POLICY APPROVAL CERTIFICATE          │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  Document: Appraiso Data Recovery Process Policy & SOP (POL-SEC-CIS-11.1)   │
  │  Scope: All GCP Projects (newaiproject-510015, NPD, QA, PROD), Cloud SQL,   │
  │         GCS Buckets, Qdrant Vector DB, Secret Manager, and Terraform State  │
  │                                                                             │
  │  "I have reviewed the Appraiso Data Recovery Process Policy, the Scope &    │
  │   Priority Matrix (RTO/RPO & Restore Order), and the backup security        │
  │   controls. I confirm these specifications satisfy CIS Control 11 (11.1)."  │
  │                                                                             │
  │  Reviewed by: Cloud Security Engineering Lead                               │
  │  Date:        November 12, 2026                                             │
  │  Approved by: Head of Information Security & Compliance                     │
  │  Date:        November 12, 2026                                             │
  │                                                                             │
  │  STATUS: COMPLIANT & BASELINE RATIFIED                                      │
  └─────────────────────────────────────────────────────────────────────────────┘
```
