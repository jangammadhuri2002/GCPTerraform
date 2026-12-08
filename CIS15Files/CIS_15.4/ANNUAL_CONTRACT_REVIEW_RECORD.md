# CIS 15.4: Annual Contract Security Review Record
## Formal Evaluation Log for Third-Party Contractual Security Clauses

In accordance with **CIS Critical Security Control 15 (Safeguard 15.4)**, all active service provider contracts must be reviewed **annually** to ensure security requirements, incident notification SLAs, and data protection clauses remain enforceable and aligned with current risk thresholds.

---

### 1. Annual Review & Version Log

| Review Cycle | Version | Review Date | Reviewed By | Role | Outcome / Changes Summary | Next Review Due |
| :---: | :---: | :---: | :---: | :--- | :--- | :---: |
| **Initial 2026 Baseline** | `1.0.0` | November 17, 2026 | Cloud Security Architect & MSXI Legal Counsel | Appraiso Governance Team | Formal audit of contract terms across all 8 service providers; verified 24h breach notification, AES-256/TLS 1.3 encryption, and right to audit across GCP, MSXI, Cloud Identity, Firebase, Entra ID, GitHub, Qdrant, and Mailgun; standard DPA schedule established. | **November 17, 2027** |

---

### 2. Annual Contract Security Review Checklist

| Check Item | Description | 2026 Status | Verified By |
| :--- | :--- | :---: | :--- |
| **1. 6 Mandatory Clauses Audited** | Verify all 8 providers have documented contract terms covering security baseline, incident SLA, encryption, regulations, audit rights, and deletion. | **PASS** | Cloud Security |
| **2. 24-Hour Breach Notification** | Confirm contracts or DPAs enforce rapid notification (< 24h or without undue delay). | **PASS** | MSXI InfoSec |
| **3. Transit & Rest Encryption** | Confirm enforceable commitments for AES-256 at rest and TLS 1.3 in transit. | **PASS** | Lead DevOps |
| **4. Right to Audit Enforced** | Confirm independent auditor SOC 2 / ISO reports are legally accessible upon request. | **PASS** | MSXI Legal |
| **5. Data Destruction Commitments** | Verify 30-day post-termination data return and crypto-shredding clauses. | **PASS** | Database Admin |

---

### 3. Formal Sign-Off & Approvals

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.4 CONTRACT SECURITY APPROVAL
================================================================================

Review Cycle:          2026-2027 Annual Baseline
Policy Identifier:     POL-SEC-CIS-15.4 (Version 1.0.0)
Effective Date:        November 17, 2026
Next Scheduled Review: November 17, 2027

Lead Sign-Offs:
  [APPROVED] Head of Cloud Security & Compliance    - Nov 17, 2026
  [APPROVED] MSXI Data Governance & Privacy Officer - Nov 17, 2026
  [APPROVED] Lead DevOps & Platform Engineer        - Nov 17, 2026

Status: COMPLIANT & ACTIVELY ENFORCED
================================================================================
```
