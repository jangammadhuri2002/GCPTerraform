# CIS 15.3: Annual Classification Review Record
## Formal Evaluation Log for Service Provider Criticality Tiering
**Standard:** CIS Critical Security Controls (v8 / v8.1) — Safeguard 15.3 (IG2)  
**Governance Standard:** MET-SEC-CIS-15.3  
**Review Cycle:** 2026-2027 Annual Baseline  
**Effective Date:** November 17, 2026  
**Next Review Due:** November 17, 2027  

In accordance with **CIS Critical Security Control 15 (Safeguard 15.3)**, service provider classifications and tiering assessments must be reviewed and re-evaluated **annually**, or when significant architectural changes occur that impact this safeguard.

---

### 1. Annual Review & Version Log

| Review Cycle | Version | Review Date | Reviewed By | Role | Outcome / Changes Summary | Next Review Due |
| :---: | :---: | :---: | :---: | :--- | :--- | :---: |
| **Initial 2026 Baseline** | `2.0.0` | November 17, 2026 | Cloud Security Architect & MSXI Data Governance Lead | Appraiso Governance Team | Formal evaluation of all 13 verified service providers against the 4-dimensional quantitative risk formula (Data sensitivity, operational criticality, critical dependency, and access extent); 6 providers classified Tier 1 (GCP, Vertex AI, Firebase, Cloud Identity, Entra ID, MSXI), 3 providers classified Tier 2 (Document AI, GitHub Enterprise, Qdrant), 4 providers classified Tier 3 (Mailgun, MS Graph API, jsDelivr, UI Avatars); verified boundary custody. | **November 17, 2027** |

---

### 2. Annual Classification Review Checklist

| Check Item | Description | 2026 Status | Verified By |
| :--- | :--- | :---: | :--- |
| **1. 4-Dimensional Scoring Complete** | Verify all 13 service providers have numerical scores for Data Sensitivity, Operational Criticality, Dependency, and Access Extent. | **PASS** | Cloud Security |
| **2. Tier 1 Mission-Critical Validation** | Confirm GCP Console, Vertex AI, MSXI, Cloud Identity, Firebase, and Entra ID meet Tier 1 threshold (Score >= 4.00). | **PASS** | Lead DevOps |
| **3. Tier 2 Dependency Validation** | Confirm Document AI, GitHub Enterprise, and Qdrant meet Tier 2 threshold (Score 2.50 - 3.99). | **PASS** | AI Lead |
| **4. Tier 3 Supporting Service Validation** | Confirm Mailgun, Microsoft Graph API, jsDelivr, and UI Avatars meet Tier 3 threshold (Score < 2.50). | **PASS** | Platform Eng |
| **5. Management Boundary Factor** | Verify that Directly Managed vs MSXI Corporate Managed vs External SaaS designations are reflected in risk profiles. | **PASS** | MSXI InfoSec |

---

### 3. Formal Sign-Off & Approvals

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.3 CLASSIFICATION APPROVAL
================================================================================

Review Cycle:          2026-2027 Annual Baseline
Methodology:           MET-SEC-CIS-15.3 (Version 2.0.0)
Effective Date:        November 17, 2026
Next Scheduled Review: November 17, 2027

Lead Sign-Offs:
  [APPROVED] Head of Cloud Security & Compliance    - Nov 17, 2026
  [APPROVED] MSXI Data Governance & Privacy Officer - Nov 17, 2026
  [APPROVED] Lead DevOps & Platform Engineer        - Nov 17, 2026

Status: COMPLIANT & ACTIVELY ENFORCED
================================================================================
```
