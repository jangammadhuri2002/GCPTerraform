# CIS 17.3 — Establish and Maintain an Enterprise Process for Reporting Incidents
## START HERE — Master Implementation & Auditor Guide
### Appraiso (MSXI) | GCP Project: `newaiproject-510015` | Effective: November 18, 2026

---

> **CIS Control:** 17.3 | **Implementation Group:** IG1  
> **Asset Type:** Data | **Security Function:** Respond  
> **Policy Document:** `POL-SEC-CIS-17.3`  
> **Owner:** Head of Cloud Security, Appraiso MSXI

---

## 1. Purpose of This Control

CIS 17.3 requires that every organization establish and maintain a **documented, communicated, and exercised process** by which any workforce member can report a suspected or confirmed security incident. For Appraiso, this means that any employee, contractor, or vendor who observes anomalous behavior in the GCP environment — from an unauthorized Cloud Console login to a suspicious Firebase Auth pattern — has a clear, low-friction path to escalate it immediately.

This folder contains:

| File | Purpose |
|------|---------|
| `APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md` | Formal policy (POL-SEC-CIS-17.3) |
| `ANNUAL_REVIEW_RECORD.md` | Signed annual review log |
| `CIS_17_3_AUDITOR_EVIDENCE.csv` | Auditor evidence (8 PASS checks) |
| `CIS_17_3_INCIDENT_REPORTING_PROCEDURE_MATRIX.csv` | Per-incident-type reporting matrix |
| `generate_cis17_3_standalone_doc.py` | Python doc generator |
| `scripts/verify_repo_reporting_process_baseline.ps1` | PowerShell audit script |
| `templates/INCIDENT_REPORT_SUBMISSION_TEMPLATE.md` | Employee report template |

---

## 2. Reporting Process Overview

The Appraiso incident reporting process is a **three-tier funnel**:

```
 TIER 1 — Immediate Detection (automated or human)
      ↓  < 15 minutes to acknowledge
 TIER 2 — Triage & Severity Classification by IR Lead
      ↓  < 1 hour (Critical) / < 4 hours (High) / < 24 hours (Medium)
 TIER 3 — Escalation to MSXI Governance / Regulatory bodies
```

**Key principle:** When in doubt, report. False positives are acceptable; unreported true positives are not.

---

## 3. What Must Be Reported

Any workforce member must report the following events **immediately** upon observation or reasonable suspicion:

### 3.1 Tier 1 — Critical (< 1 Hour)
| Event Type | Appraiso Asset Involved | Indicator |
|------------|------------------------|-----------|
| Unauthorized GCP Console / API access | IAM, Cloud Console (`newaiproject-510015`) | Login from unknown IP, failed MFA |
| Cloud SQL PII data export anomaly | Cloud SQL MS SQL Server (`appraiso-db`) | `bcp` or `BULK INSERT` from unexpected principal |
| Firebase Auth brute-force or token theft | Firebase Auth (Appraiso user auth) | >50 failed logins/min on a single UID |
| WIF token abuse / exfiltration | Workload Identity Pool `appraiso-msxi-wif` | GitHub Actions OIDC token replayed outside CI |
| Ransomware / malware on Qdrant VM | Qdrant Vector DB VM (NPD/QA/PRD) | Unusual CPU, encrypted volume, C2 traffic |
| Secret Manager unauthorized access | GCP Secret Manager (API keys, DB passwords) | `projects/newaiproject-510015/secrets/*` accessed by unknown SA |

### 3.2 Tier 2 — High (< 4 Hours)
| Event Type | Appraiso Asset Involved | Indicator |
|------------|------------------------|-----------|
| Cloud Run service disruption | `appraiso-backend-api` Cloud Run | HTTP 5xx spike, container crash-loop |
| GCS evidence bucket deletion or modification | `gs://appraiso-*-evidence` buckets | `storage.buckets.delete` in audit log |
| DLP policy violation alert | Cloud DLP (scanning appraisal documents) | PII detected in non-designated storage |
| Secret Manager secret version rotation failure | All GCP secrets | Rotation job failure alert |

### 3.3 Tier 3 — Medium (< 24 Hours)
| Event Type | Indicator |
|------------|-----------|
| Phishing email targeting Appraiso staff | Report to security@appraiso.msxi.com |
| Suspicious Vertex AI / Document AI API usage | Unusual model invocation patterns |
| Mailgun relay abuse | Unexpected outbound email volume from Appraiso domain |

---

## 4. Who to Contact & Reporting Channels

### 4.1 Primary Channel — Microsoft Teams
- **Channel:** `#security-incidents` (Appraiso MSXI Teams workspace)
- **Use for:** All Tier 1 and Tier 2 incidents
- **Response SLA:** IR Lead acknowledges within **15 minutes** during business hours

### 4.2 Backup Channel — Email
- **Address:** `security@appraiso.msxi.com`
- **Use for:** When Teams is unavailable, or for Tier 3 (Medium) incidents
- **Response SLA:** IR Lead acknowledges within **2 hours**

### 4.3 Emergency Channel — Direct Call
- **Use for:** Active data breach, ransomware, or when Teams/email are compromised
- **Contact:** IR Lead (Head of Cloud Security) → then MSXI Data Governance Officer
- **On-call rotation:** Maintained in MSXI HR system under "Security On-Call"

### 4.4 Escalation Path for PII / Restricted Data Incidents
```
Reporter
  → #security-incidents (Teams)
    → IR Lead (Head of Cloud Security)
      → MSXI Data Governance Officer
        → MSXI Legal (if GDPR/DPDP Act triggers)
          → Regulatory Authority (if required, 72-hour clock)
```

---

## 5. Reporting Timeframes by Severity

| Severity | Definition | Reporting Target | Escalation |
|----------|-----------|-----------------|-----------|
| **Critical** | Active breach, data exfiltration, ransomware | < 1 hour | Immediate: IR Lead + MSXI DGO |
| **High** | Unauthorized access attempt, service disruption | < 4 hours | IR Lead within SLA |
| **Medium** | Suspicious activity, policy violation | < 24 hours | IR Lead at next standup |
| **Low** | Informational anomaly, false positive | < 72 hours | Log in JIRA Security board |

---

## 6. How to File a Report

1. **Navigate to** `templates/INCIDENT_REPORT_SUBMISSION_TEMPLATE.md` in this folder.
2. **Fill in** all mandatory fields (Date/Time, Incident Type, Affected Systems, Description, Immediate Actions).
3. **Post** the completed report to `#security-incidents` Teams channel.
4. **Email** a copy to `security@appraiso.msxi.com` for audit trail.
5. **Tag** `@IR-Lead` in Teams for Critical/High incidents.

---

## 7. Mandatory Reporting — MSXI Governance

The following incident types **require mandatory escalation** to the MSXI Data Governance Officer **regardless of containment status**:

- Any incident involving **Restricted PII** (vehicle owner PII, appraisal financial data)
- Any incident triggering **GDPR-adjacent** obligations (EU-domiciled data subjects)
- Any incident triggering **India DPDP Act** obligations (India-based data)
- Any incident impacting **TISAX** certification scope (automotive OEM data)

MSXI Governance must be notified **within 2 hours** of IR Lead confirmation for all above.

---

## 8. Workforce Communication

### 8.1 Training Delivery
- All Appraiso workforce members receive incident reporting awareness training **at onboarding**.
- Annual refresher delivered via MSXI LMS (Learning Management System).
- Tabletop exercise covering reporting procedures — minimum **annually**.

### 8.2 Poster / Quick Reference
- One-page "How to Report a Security Incident" card posted in:
  - Appraiso SharePoint intranet (Security section)
  - Pinned message in `#security-incidents` Teams channel
  - MSXI employee handbook (Section 8: Security Responsibilities)

---

## 9. Auditor Guidance

| Check | Evidence Location | Expected Result |
|-------|------------------|----------------|
| Reporting process documented | This folder / `APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md` | ✅ PASS |
| Incident types defined | `CIS_17_3_INCIDENT_REPORTING_PROCEDURE_MATRIX.csv` | ✅ PASS |
| Reporting timeframes defined | Policy Section 3 | ✅ PASS |
| Channels communicated | Policy Section 4 | ✅ PASS |
| Mandatory escalation path | Policy Section 5 | ✅ PASS |
| Employee template available | `templates/INCIDENT_REPORT_SUBMISSION_TEMPLATE.md` | ✅ PASS |
| Annual review completed | `ANNUAL_REVIEW_RECORD.md` | ✅ PASS |
| Audit evidence CSV | `CIS_17_3_AUDITOR_EVIDENCE.csv` | ✅ 8 PASS rows |

Run `scripts\verify_repo_reporting_process_baseline.ps1` to generate a fresh evidence CSV for auditors.

---

*Last Reviewed: November 18, 2026 | Next Review: November 2027*  
*Control Owner: Head of Cloud Security, Appraiso MSXI*
