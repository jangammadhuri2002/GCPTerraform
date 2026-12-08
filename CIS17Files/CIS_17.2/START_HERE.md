# CIS 17.2 - Establish and Maintain Contact Information for Reporting Security Incidents
## START HERE: Master Implementation & Auditor Guide
### Appraiso / MSX International · GCP Project `newaiproject-510015`
**Policy ID:** `POL-SEC-CIS-17.2` | **Effective:** November 18, 2026 | **Classification:** Internal – Restricted

---

## ⚡ 1-Click Quick Commands

```powershell
# ── Offline baseline audit (no GCP API calls required) ──────────────────────
.\scripts\verify_repo_contact_register_baseline.ps1

# ── Generate Word + HTML compliance deliverables ────────────────────────────
python generate_cis17_2_standalone_doc.py
```

Both commands must be run from inside the `CIS_17.2\` folder.

---

## 1. Control Summary

| Attribute | Detail |
|-----------|--------|
| **CIS Control** | 17.2 – Establish and Maintain Contact Information for Reporting Security Incidents |
| **Implementation Group** | IG1 (Foundational — applies to all Appraiso environments) |
| **Policy ID** | POL-SEC-CIS-17.2 |
| **Scope** | All GCP environments (NPD, QA, PROD), Cloud Run, Cloud SQL, WIF, Teams channels, external vendors |
| **Owner** | Head of Cloud Security |
| **Review Cadence** | Annual (next review: November 2027) |
| **Last Reviewed** | November 18, 2026 (Cycle 1 – Initial Baseline) |

---

## 2. Artifacts Directory Map

```
CIS_17.2/
├── START_HERE.md                                   ← You are here
├── APPRAISO_INCIDENT_CONTACT_MANAGEMENT_POLICY.md  ← Formal policy (POL-SEC-CIS-17.2)
├── ANNUAL_REVIEW_RECORD.md                         ← Formal sign-off record (Cycle 1)
├── CIS_17_2_AUDITOR_EVIDENCE.csv                   ← Machine-verified proof of compliance
├── CIS_17_2_INCIDENT_CONTACT_REGISTER.csv          ← 13-contact verified directory
├── generate_cis17_2_standalone_doc.py              ← Word + HTML deliverable compiler
├── scripts/
│   └── verify_repo_contact_register_baseline.ps1   ← Automated PowerShell baseline verifier
└── templates/
    └── ANNUAL_CONTACT_VERIFICATION_CHECKLIST.md    ← Contact verification test checklist
```

---

## 3. Real Team Operational Architecture (No Imaginary DB Team)

In Appraiso's lean cloud engineering architecture, database operations are handled collaboratively between two technical functions:
1. **Cloud / DevOps Engineer:** Direct custody of the Cloud SQL instance, Terraform configurations, automated daily backups, 7-day Point-in-Time Recovery (PITR), and private VPC network peering.
2. **Backend Application Developer:** Direct custody of application SQL queries, schema updates, transaction rollbacks, API connection pooling, and data logic bugs in Cloud Run.
3. **Head of Cloud Security:** Direct custody of IAM database credentials, Secret Manager rotation, and Cloud SQL audit logging.

---

## 4. Four-Tier Contact Hierarchy

1. **Tier 1: Internal Emergency Command** (Head of Cloud Security, Lead DevOps, Backend Developer)
2. **Tier 2: Upstream Operations & Intake** (Client Business Project Lead, MS Teams `#appraiso-cloud-ops` channel)
3. **Tier 3: Cloud & Upstream Platforms** (Google Cloud Emergency Support, Firebase Abuse, Mailgun Security)
4. **Tier 4: Legal, Insurance & Government CSIRTs** (Legal/Privacy, Cyber Insurance Carrier, CERT-In, Cybercrime Portal)

---

## 5. Compliance Verification Summary

Run `.\scripts\verify_repo_contact_register_baseline.ps1` to re-verify the repository offline. All checks are verified compliant for CIS 17.2 IG1.
