# CIS 11.1 Master Cheat Sheet & Start Here Guide
## Zero-Confusion Manual: Data Recovery Process, Method A Terraform Templates & Auditor CSV Proof

📄 **[📥 Official Auditor Submission Word Document (`Appraiso_CIS_11.1_Data_Recovery_Process.docx`)](./Appraiso_CIS_11.1_Data_Recovery_Process.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report (`Appraiso_CIS_11.1_Data_Recovery_Process.html`)](./Appraiso_CIS_11.1_Data_Recovery_Process.html)** *(Open in browser and press Ctrl+P to save as PDF)*  
📊 **[✅ Auditor Evidence CSV (`CIS_11_1_AUDITOR_EVIDENCE.csv`)](./CIS_11_1_AUDITOR_EVIDENCE.csv)**

---

## 1. The Big Picture in 30 Seconds

Under **CIS Safeguard 11.1 (Establish and Maintain a Data Recovery Process — IG1)**, an auditor verifies **4 things**:
1. **Scope:** What Appraiso data/systems are backed up vs. rebuilt from code/IaC.
2. **Prioritization (RTO / RPO & Order):** What gets restored first during an outage (`Tier 0 -> Tier 1 -> Tier 2 -> Tier 3`).
3. **Backup Security:** Proof that backups are encrypted, non-public, and protected from deletion/tampering.
4. **Annual Review:** Proof that the policy is reviewed annually or after major changes.

**Chosen Implementation Standard (Method A — Terraform-First):** All recovery settings (backups, PITR, versioning, soft-delete, snapshot schedules, public-access block) are baked directly into Terraform templates on Day 1 whenever infrastructure is created.

---

## 2. Master File Map (What Each File Does)

| Deliverable | Purpose | File |
| :--- | :--- | :--- |
| **Formal Policy & Runbook (`POL-SEC-CIS-11.1`)** | Complete written policy, scope, RTO/RPO tiers, backup security controls, and emergency restore runbook. | [`APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md`](./APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md) |
| **Asset Recovery Matrix (CSV)** | Granular inventory of 17 Appraiso asset groups (`DC-01`–`DC-22`, `IAC-01`, `APP-01`) with RTO, RPO, and backup method. | [`DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv`](./DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv) |
| **Annual Review & Sign-Off** | Cycle 1 ratification record & change-control triggers. | [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) |
| **Word & HTML Report Generator** | Rebuilds `.docx` and printable `.html` auditor packages in 1 second after any edit. | [`generate_cis11_1_standalone_doc.py`](./generate_cis11_1_standalone_doc.py) |
| **Method A Terraform Templates** | Ready-to-use Day-1 Terraform templates for Cloud SQL, GCS buckets, Qdrant VM snapshots, and recovery vault (not applied to GCP). | [`terraform/`](./terraform/) |
| **Restore / Drill Template** | Copy-paste execution checklist for production recovery or restore drills. | [`templates/INCIDENT_RESTORE_DRILL_TEMPLATE.md`](./templates/INCIDENT_RESTORE_DRILL_TEMPLATE.md) |
| **Auditor Proof & CSV Generator** | Verifies all CIS 11.1 docs, existing `infra/`, and Method A Terraform templates; outputs `CIS_11_1_AUDITOR_EVIDENCE.csv` & `.md`. | [`scripts/verify_repo_recovery_baseline.ps1`](./scripts/verify_repo_recovery_baseline.ps1) |
| **Read-Only Live GCP Auditor** | Optional read-only script to inspect live Cloud SQL, GCS, GCE disks, and Secret Manager in GCP when needed. | [`scripts/audit_cis_11_1_readiness.ps1`](./scripts/audit_cis_11_1_readiness.ps1) |

---

## 3. Ready-to-Execute Commands (Local / Zero GCP Changes)

### A. Generate Auditor Proof CSV & Markdown Report
Verifies all CIS 11.1 requirements, existing Terraform (`infra/sql.tf`, `infra/storage.tf`, `infra/secrets.tf`), and Method A templates, generating `CIS_11_1_AUDITOR_EVIDENCE.csv` and `CIS_11_1_REPO_BASELINE_PROOF.md`:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.1\scripts\verify_repo_recovery_baseline.ps1"
```

### B. Regenerate Auditor Word Document (`.docx`) & Printable HTML
```powershell
python "d:\appraiso-demo\CIS11Files\CIS_11.1\generate_cis11_1_standalone_doc.py"
```

### C. Validate Method A Terraform Templates Locally (No GCP Apply)
```powershell
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.1\terraform" init -backend=false
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.1\terraform" validate
```

### D. Optional Read-Only Live GCP Fetch (When Authenticated)
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.1\scripts\audit_cis_11_1_readiness.ps1" -ProjectId "newaiproject-510015"
```

---

## 4. Appraiso Restore Priority Summary (Quick Reference)

1. **Tier 0 (`<= 1h` RTO, `0` RPO):** Secret Manager (`DC-08`) + Terraform State (`DC-11`) + GitHub IaC (`IAC-01`)
2. **Tier 1 (`<= 4h` RTO, `<= 15m` RPO):** Cloud SQL MS SQL (`DC-02, 03, 04, 06, 07, 18, 22`) -> Cloud Run API (`APP-01`, `<= 2h`)
3. **Tier 2 (`<= 8h` RTO, `<= 24h` RPO):** Evidence & Signed Audit GCS Buckets (`DC-01`, `DC-09`) + Qdrant Vector DB (`DC-05`)
4. **Tier 3 (`<= 24h` RTO, `<= 24–72h` RPO):** OEM Guided Reference Docs (`daf_*`, `ford_italy_*`, `volvo_*`), Static Logos (`DC-21`), Quarantine (`DC-12`)
