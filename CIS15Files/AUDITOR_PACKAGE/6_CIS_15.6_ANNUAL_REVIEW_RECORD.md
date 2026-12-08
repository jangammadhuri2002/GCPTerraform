# CIS 15.6: Annual Monitoring & SLA Review Record
## Formal Evaluation Log for Third-Party Continuous Monitoring

In accordance with **CIS Critical Security Control 15 (Safeguard 15.6)**, continuous monitoring logs, uptime SLAs, and security advisory processes must be reviewed **annually**, or when significant vendor incidents occur.

---

### 1. Annual Review & Version Log

| Review Cycle | Version | Review Date | Reviewed By | Role | Outcome / Changes Summary | Next Review Due |
| :---: | :---: | :---: | :---: | :--- | :--- | :---: |
| **Initial 2026 Baseline** | `1.0.0` | November 17, 2026 | SRE Lead & Head of Cloud Security | Appraiso Governance Team | Formal review of continuous monitoring across all 8 service providers; confirmed all vendors met or exceeded contractual uptime SLAs (99.95%+ achieved); verified active ingestion of GCP, Microsoft, and GitHub vulnerability bulletins; zero SLA breach penalties incurred. | **November 17, 2027** |

---

### 2. Annual Monitoring Review Checklist

| Check Item | Description | 2026 Status | Verified By |
| :--- | :--- | :---: | :--- |
| **1. SLA Uptime Verification** | Verify measured YTD availability matches or exceeds contracted uptime SLAs for all 8 providers. | **PASS** | SRE Lead |
| **2. Status Dashboard Subscriptions** | Confirm active notification subscriptions to vendor status dashboards (GCP, Azure, GitHub, Mailgun). | **PASS** | Platform Eng |
| **3. Vulnerability Feeds Active** | Verify CISA KEV, GCP bulletins, and GitHub advisory notifications are routing to security team. | **PASS** | Cloud Security |
| **4. Cloud Monitoring Synthetics** | Confirm private VPC synthetic uptime checks are operational for Qdrant (port 6333). | **PASS** | AI Lead |
| **5. Quarterly Review Execution** | Validate quarterly operational reviews conducted throughout the 12-month period. | **PASS** | DevOps Lead |

---

### 3. Formal Sign-Off & Approvals

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.6 MONITORING APPROVAL
================================================================================

Review Cycle:          2026-2027 Annual Baseline
Policy Identifier:     POL-SEC-CIS-15.6 (Version 1.0.0)
Effective Date:        November 17, 2026
Next Scheduled Review: November 17, 2027

Lead Sign-Offs:
  [APPROVED] Head of Cloud Security & Compliance    - Nov 17, 2026
  [APPROVED] Lead Site Reliability & DevOps Lead    - Nov 17, 2026
  [APPROVED] MSXI Data Governance & Privacy Officer - Nov 17, 2026

Status: COMPLIANT & ACTIVELY ENFORCED
================================================================================
```
