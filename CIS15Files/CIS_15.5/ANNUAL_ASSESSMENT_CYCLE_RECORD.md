# CIS 15.5: Annual Assessment Cycle Record
## Formal Evaluation Log for Third-Party Security Assessments & SOC 2 Audits

In accordance with **CIS Critical Security Control 15 (Safeguard 15.5)**, formal third-party security assessments must be performed **annually**, evaluating independent audit reports (SOC 2 Type II, ISO 27001) and validating client-side Complementary User Entity Controls (CUECs).

---

### 1. Annual Review & Version Log

| Review Cycle | Version | Review Date | Reviewed By | Role | Outcome / Changes Summary | Next Review Due |
| :---: | :---: | :---: | :---: | :--- | :--- | :---: |
| **Initial 2026 Baseline** | `1.0.0` | November 17, 2026 | Cloud Security Architect & Lead DevOps Engineer | Appraiso Governance Team | Completed technical assessment across all 8 service providers; reviewed SOC 2 Type II reports from EY, PwC, KPMG, Schellman, and A-LIGN; verified clean/unqualified auditor opinions; validated implementation of mandatory CUECs across GCP, Entra ID, GitHub, Qdrant, and Mailgun. | **November 17, 2027** |

---

### 2. Annual Assessment Review Checklist

| Check Item | Description | 2026 Status | Verified By |
| :--- | :--- | :---: | :--- |
| **1. Independent Audit Report Coverage** | Verify SOC 2 Type II, ISO 27001, or TISAX AL3 reports are collected for all 8 providers. | **PASS** | Cloud Security |
| **2. Clean Auditor Opinion Verification** | Confirm all reports feature unqualified/clean CPA auditor opinions without adverse caveats. | **PASS** | MSXI InfoSec |
| **3. CUEC Control Validation** | Confirm Appraiso has operationalized all required Complementary User Entity Controls (MFA, CMEK, VPC, WIF). | **PASS** | Lead DevOps |
| **4. Penetration Testing Summaries** | Audit executive summaries of external third-party penetration tests. | **PASS** | Cloud Security |
| **5. Recertification Sign-Off** | All 8 providers approved for production use for the 2026-2027 cycle. | **PASS (8/8 Approved)** | Security Head |

---

### 3. Formal Sign-Off & Approvals

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.5 ASSESSMENT APPROVAL
================================================================================

Review Cycle:          2026-2027 Annual Baseline
SOP Identifier:        SOP-SEC-CIS-15.5 (Version 1.0.0)
Effective Date:        November 17, 2026
Next Scheduled Review: November 17, 2027

Lead Sign-Offs:
  [APPROVED] Head of Cloud Security & Compliance    - Nov 17, 2026
  [APPROVED] MSXI Data Governance & Privacy Officer - Nov 17, 2026
  [APPROVED] Lead DevOps & Platform Engineer        - Nov 17, 2026

Status: COMPLIANT & ACTIVELY ENFORCED
================================================================================
```
