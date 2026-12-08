# CIS Safeguard 8.1: Annual Policy Review & Change Control Record

This document records the formal annual reviews, updates, and executive sign-offs for the **Appraiso Audit Log Management Policy and Standard Operating Procedure (POL-SEC-CIS-8.1)** in strict compliance with **CIS Critical Security Control 8 (Safeguard 8.1)**.

---

## 1. Governance Mandate

> **CIS Safeguard 8.1 Requirement:**  
> *"Review and update the documentation annually, or when significant enterprise changes occur that could impact this Safeguard."*

### Review Triggers:
1. **Annual Scheduled Review:** Every 12 months from the last approval date.
2. **Major Architecture Change:** Addition of new cloud providers, multi-region expansions, or adoption of new database engines.
3. **Major Incident / Post-Mortem:** If a security event reveals an audit gap or logging failure.
4. **Regulatory / Compliance Updates:** Changes to SOC 2, ISO 27001, GDPR, or CIS benchmarks.

---

## 2. Annual Review History & Sign-Off Log

| Review Cycle | Review Date | Review Type | Changes / Amendments Made | Reviewed By | Approved By (CISO / Security Head) | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Cycle 1 (Initial)** | **November 9, 2026** | **Initial Baseline & CIS 8.1-8.3 Alignment** | Formulated baseline policy; established 400-day locked retention on `_Required` bucket; defined IAM separation of duties; mapped 17 cloud asset types. | Cloud Security Lead | CISO / Compliance Director | **APPROVED & ACTIVE** |
| **Cycle 2 (Next)** | *Scheduled: Nov 2027* | Annual Periodic | *Pending Next Annual Cycle* | SecOps Lead | CISO | *Upcoming* |

---

## 3. Formal Sign-Off Certificate (Cycle 1 - 2026)

```
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 EXECUTIVE AUDIT LOG POLICY APPROVAL CERTIFICATE             │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  Document: Appraiso Enterprise Audit Log Management Policy (POL-SEC-CIS-8.1)│
  │  Scope: All GCP Projects (newaiproject-510015, NPD, QA, PROD), Cloud SQL,  │
  │         Storage Buckets, IAM, VPC Networks, and Microservices               │
  │                                                                             │
  │  "I have reviewed the Appraiso Audit Log Management Policy, the associated  │
  │   Logging Requirements Matrix, and the IAM access control assignments.     │
  │   I confirm that the specifications satisfy CIS Control 8 (Safeguards       │
  │   8.1, 8.2, and 8.3) and fulfill all organizational regulatory mandates."   │
  │                                                                             │
  │  Reviewed by: Cloud Security Engineering Lead                               │
  │  Date: November 9, 2026                                                     │
  │  Approved by: Head of Information Security & Compliance                     │
  │  Date: November 9, 2026                                                     │
  │                                                                             │
  │  STATUS: COMPLIANT & FULLY RATIFIED                                         │
  └─────────────────────────────────────────────────────────────────────────────┘
```
