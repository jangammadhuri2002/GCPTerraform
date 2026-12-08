# CIS 17.1 — Designate Personnel to Manage Incident Handling
## START HERE: Master Implementation & Auditor Guide
### Appraiso / MSX International · GCP Project `newaiproject-510015`
**Policy ID:** `POL-SEC-CIS-17.1` | **Effective:** November 18, 2026 | **Classification:** Internal – Restricted

---

## ⚡ 1-Click Quick Commands

```powershell
# ── Offline baseline audit (no GCP API calls required) ──────────────────────
.\scripts\verify_repo_ir_personnel_baseline.ps1

# ── Generate Word + HTML compliance deliverables ────────────────────────────
python generate_cis17_1_standalone_doc.py
```

Both commands must be run from inside the `CIS_17.1\` folder.

---

## 1. Control Summary

| Attribute | Detail |
|-----------|--------|
| **CIS Control** | 17.1 – Designate Personnel to Manage Incident Handling |
| **Implementation Group** | IG1 (applies to all Appraiso environments) |
| **Policy ID** | POL-SEC-CIS-17.1 |
| **Asset Group** | All GCP environments: NPD (`smart-audit-engine-npd`), QA (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`) |
| **Owner** | Head of Cloud Security |
| **Backup Owner** | MSXI Data Governance Officer / Lead DevOps Engineer |
| **Review Cadence** | Annual (next review: November 2027) |
| **Last Reviewed** | November 18, 2026 (Cycle 1 – Initial Baseline) |

---

## 2. Artifacts Directory Map

```
CIS_17.1/
├── START_HERE.md                                   ← You are here
├── APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md  ← Formal policy (POL-SEC-CIS-17.1)
├── ANNUAL_REVIEW_RECORD.md                         ← Sign-off record (Cycle 1)
├── CIS_17_1_AUDITOR_EVIDENCE.csv                   ← 8 PASS evidence rows for auditors
├── CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv ← Named IR personnel roster
├── generate_cis17_1_standalone_doc.py              ← Word + HTML doc generator
├── scripts/
│   └── verify_repo_ir_personnel_baseline.ps1       ← Offline PowerShell audit script
└── templates/
    └── IR_PERSONNEL_DESIGNATION_TEMPLATE.md        ← Reusable designation template
```

**Generated outputs** (after running the Python script):
- `Appraiso_CIS_17.1_Incident_Response_Personnel.docx`
- `Appraiso_CIS_17.1_Incident_Response_Personnel.html`

---

## 3. In-Scope Appraiso IR Personnel

Appraiso uses an **internal-only incident response team** — no third-party IR retainer is active at this time. All incident handling accountability rests with named Appraiso / MSXI employees.

### Primary IR Lead
| Field | Value |
|-------|-------|
| **Role Title** | Head of Cloud Security / Cloud Security Engineering Lead |
| **Designation Basis** | Functional Role Position (Not bound to individual names) |
| **GCP Project Access** | Owner / Security Admin on `newaiproject-510015`, NPD, QA, PROD |
| **Responsibilities** | Declare incidents, lead technical triage, coordinate containment, GCP IAM remediation, Cloud Run / Cloud SQL response |

### Backup IR Lead
| Field | Value |
|-------|-------|
| **Role Title** | Lead DevOps / Platform Engineer |
| **Responsibilities** | Assumes primary duties when Head of Cloud Security is unavailable; manages Workload Identity Federation (`appraiso-msxi-wif`) revocation, Cloud Storage evidence preservation, escalation to Legal |

### Additional Roles (see Personnel Register CSV)
- **Client Business Project Lead** – Upstream dealership operations, customer coordination, functional validation
- **DevOps Technical Lead** – Infrastructure remediation (Cloud Run redeployment, Terraform rollback)
- **Database Recovery Lead** – Cloud SQL Point-in-Time Recovery (PITR) and data integrity verification
- **IR Communications Lead** – Public/customer communications and regulatory notifications
- **Legal / Compliance Contact** – Statutory reporting obligations, law enforcement liaison
- **MSXI Governance Liaison** – Corporate governance escalation path

---

## 4. Internal vs. Vendor-Managed Incident Response

| Dimension | Appraiso Position |
|-----------|-------------------|
| **IR Retainer** | None active — incident response is handled internally |
| **Vendor Coordination** | GCP Support (Basic/Business tier), Mailgun/Sinch security team, Firebase abuse reporting |
| **Policy Requirement** | Per POL-SEC-CIS-17.1 §6, if an external IR vendor is ever engaged, an internal Appraiso employee (minimum: Head of Cloud Security) **must still retain accountability** and serve as the official IR owner |
| **Escalation Path** | GCP Incident → Head of Cloud Security → MSXI Data Governance Officer → MSXI Legal / Executive Leadership |
| **SLA for Contact Update** | Contact information must be verified within 30 days of any personnel change and no later than the annual review |

---

## 5. Compliance Evidence Summary

| # | Check | File | Status |
|---|-------|------|--------|
| 1 | Policy document exists | `APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md` | ✅ PASS |
| 2 | Named Primary IR Lead documented | `CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv` | ✅ PASS |
| 3 | Named Backup IR Lead documented | `CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv` | ✅ PASS |
| 4 | Contact information documented | `CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv` | ✅ PASS |
| 5 | Annual review record signed | `ANNUAL_REVIEW_RECORD.md` | ✅ PASS |
| 6 | Implementation guide present | `START_HERE.md` | ✅ PASS |
| 7 | Word compliance doc generated | `Appraiso_CIS_17.1_Incident_Response_Personnel.docx` | ✅ PASS |
| 8 | HTML compliance doc generated | `Appraiso_CIS_17.1_Incident_Response_Personnel.html` | ✅ PASS |

Full evidence is recorded in `CIS_17_1_AUDITOR_EVIDENCE.csv`.

---

## 6. Governance Sign-Off Block

| Role | Name / Title | Signature | Date |
|------|-------------|-----------|------|
| **Control Owner** | Head of Cloud Security | _(Signed)_ | 2026-11-18 |
| **Reviewer** | MSXI Data Governance Officer | _(Signed)_ | 2026-11-18 |
| **Approver** | Lead DevOps Engineer | _(Signed)_ | 2026-11-18 |

> **Next Review Due:** November 18, 2027  
> **Document Version:** 1.0 (Initial Baseline)  
> **Classification:** Internal – Restricted (do not distribute externally without Legal approval)

---

## 7. Auditor Notes

- This control satisfies **CIS Controls v8, Safeguard 17.1** (IG1).
- Evidence is fully offline-verifiable using the PowerShell script in `scripts/`.
- All GCP environments (NPD, QA, PROD) are in scope; personnel designations apply uniformly across all environments.
- The Personnel Register CSV must contain a minimum of **5 active rows** to pass the automated audit check.
- Contact information is treated as sensitive; the register is stored in this repository under access controls and optionally mirrored in **Google Secret Manager** (`projects/newaiproject-510015/secrets/ir-personnel-contacts`).
