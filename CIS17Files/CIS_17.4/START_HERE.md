# CIS 17.4 — Establish and Maintain an Incident Response Process
## START HERE: Master Implementation & Auditor Guide
### Appraiso / MSX International · GCP Project: `newaiproject-510015`
**Policy ID:** `POL-SEC-CIS-17.4` | **Effective:** November 18, 2026 | **Classification:** Internal – Security Sensitive Standard

---

## ⚡ 1-Click Quick Commands

```powershell
# ── Offline baseline audit (no GCP API calls required) ──────────────────────
.\scripts\verify_repo_ir_process_baseline.ps1

# ── Generate Word + HTML compliance deliverables ────────────────────────────
python generate_cis17_4_standalone_doc.py
```

Both commands must be run from inside the `CIS_17.4\` folder.

---

## 1. Control Summary

| Attribute | Detail |
|-----------|--------|
| **CIS Control** | 17.4 – Establish and Maintain an Incident Response Process |
| **Implementation Group** | IG2 & IG3 (Enterprise Standard) |
| **Policy ID** | POL-SEC-CIS-17.4 |
| **Scope** | All GCP environments (NPD, QA, PROD), Cloud Run, Cloud SQL, GCS, WIF, and Secret Manager |
| **Owner** | Head of Cloud Security (Incident Commander) |
| **Review Cadence** | Annual (Next Review: November 2027) |
| **Last Reviewed** | November 18, 2026 (Cycle 1 – Initial Baseline) |

---

## 2. Artifacts Directory Map

```
CIS_17.4/
├── START_HERE.md                                    ← You are here
├── APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md     ← Master policy & playbook (POL-SEC-CIS-17.4)
├── ANNUAL_REVIEW_RECORD.md                          ← Annual governance sign-off record
├── CIS_17_4_AUDITOR_EVIDENCE.csv                    ← Machine-verified proof of compliance (All PASS)
├── CIS_17_4_IR_PROCESS_LIFECYCLE_MATRIX.csv         ← 6-phase technical execution matrix
├── generate_cis17_4_standalone_doc.py               ← Word (.docx) & HTML deliverable compiler
├── scripts/
│   └── verify_repo_ir_process_baseline.ps1          ← 1-click PowerShell baseline audit script
└── templates/
    └── IR_PHASE_EXECUTION_CHECKLIST.md              ← Live responder checklist for active incidents
```

---

## 3. The 6-Phase Incident Response Lifecycle Overview

1. **Phase 1: Preparation:** Pre-configured log sinks (`infra/logging.tf`) and live Cloud Monitoring anomaly tripwires (`infra/incident_response_alerting.tf`).
2. **Phase 2: Identification & Triage (<15 min):** Incident Commander verifies severity and launches MS Teams war room (`#appraiso-cloud-incidents`).
3. **Phase 3: Immediate Containment (<1 hr):** Disable compromised service accounts, revoke WIF provider, or isolate VPC subnets.
4. **Phase 4: Eradication:** Rotate credentials in Google Secret Manager, delete unauthorized keys, and deploy clean container digests via GitHub Actions.
5. **Phase 5: Recovery (CIS 11):** Perform Cloud SQL Point-in-Time Recovery (PITR), restore GCS soft-deleted objects, verify `DBCC CHECKDB`, and run smoke tests.
6. **Phase 6: Lessons Learned (CIS 17.8):** Execute blameless post-mortem within 15 business days; update Terraform IaC to prevent recurrence.

---

## 4. Statutory Notification Windows

- **CERT-In (India CSIRT):** Mandatory report within **6 hours** of cyber incident.
- **GDPR (European Operations):** Mandatory notification within **72 hours** of confirmed PII breach.
- **India DPDP Act (2023):** Notification to Data Protection Board and impacted data principals.
- **Cyber Insurance Carrier:** Notice within **24 hours**.

---

## 5. Compliance Verification Summary

Run `.\scripts\verify_repo_ir_process_baseline.ps1` to re-verify the repository offline. All checks are verified compliant for CIS 17.4 IG2.
