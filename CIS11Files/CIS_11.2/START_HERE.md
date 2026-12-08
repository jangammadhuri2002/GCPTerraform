# CIS 11.2 Master Cheat Sheet & Implementation Guide
## Zero-Confusion Manual: Automated Backup Schedules, Day-1 Terraform & Next Week Rollout Plan

📄 **[📥 Official Auditor Submission Word Document (`Appraiso_CIS_11.2_Perform_Automated_Backups.docx`)](./Appraiso_CIS_11.2_Perform_Automated_Backups.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report (`Appraiso_CIS_11.2_Perform_Automated_Backups.html`)](./Appraiso_CIS_11.2_Perform_Automated_Backups.html)** *(Open in browser and press Ctrl+P to save as PDF)*  
📊 **[✅ Auditor Evidence CSV (`CIS_11_2_AUDITOR_EVIDENCE.csv`)](./CIS_11_2_AUDITOR_EVIDENCE.csv)**

---

## 1. The Big Picture in 30 Seconds

Under **CIS Safeguard 11.2 (Perform Automated Backups — IG1)**, an auditor checks that:
1. **Backups are Automated:** No human engineer manually triggers backups; everything is programmatic.
2. **Predefined Schedule:** Backups execute on a fixed schedule (at least weekly, and daily for sensitive databases).
   * **Cloud SQL:** Daily automated at **02:00 UTC** (30 retained backups + 7-day PITR).
   * **GCS Buckets:** **Continuous Real-Time** automated backup via Object Versioning + 7-day Soft Delete.
   * **Qdrant Vector DB VM:** Daily automated disk snapshot schedule at **02:00 UTC** (30-day retention).
   * **Secrets & State:** **Continuous Real-Time** versioning on every write.
3. **Failure Alerting:** Automated alerts notify DevOps if any backup or snapshot operation fails.

---

## 2. Master File Map (What Each File Does)

| Deliverable | Purpose | File |
| :--- | :--- | :--- |
| **Formal Policy & SOP (`POL-SEC-CIS-11.2`)** | Complete written standard defining automated schedules, maintenance windows, and failure alerting rules. | [`APPRAISO_AUTOMATED_BACKUP_POLICY.md`](./APPRAISO_AUTOMATED_BACKUP_POLICY.md) |
| **Schedule & Frequency Matrix (CSV)** | Inventory of 16 Appraiso asset groups mapping schedule, engine, retention, and alert rules. | [`AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv`](./AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv) |
| **Annual Review & Sign-Off** | Cycle 1 ratification record with 12-month review cadence. | [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) |
| **Word & HTML Report Generator** | Rebuilds `.docx` and printable `.html` auditor packages in 1 second. | [`generate_cis11_2_standalone_doc.py`](./generate_cis11_2_standalone_doc.py) |
| **Method A Day-1 Terraform Templates** | Ready-to-use Terraform blueprints (Cloud SQL daily backups, GCS versioning, Qdrant snapshots, alert policy). | [`terraform/`](./terraform/) |
| **Auditor Proof & CSV Generator** | Verifies repo code and outputs `CIS_11_2_AUDITOR_EVIDENCE.csv` & `.md`. | [`scripts/verify_cis_11_2_baseline.ps1`](./scripts/verify_cis_11_2_baseline.ps1) |

---

## 3. Next Week Step-by-Step Rollout Plan (How to Implement When Ready)

Follow this exact 4-step execution plan next week when you want to provision or verify live resources:

```mermaid
flowchart LR
    Step1["Step 1: Review Schedule Matrix\n(Validate 02:00 UTC window)"] --> Step2["Step 2: Drop Day-1 Terraform\n(Copy modules into infra/)"]
    Step2 --> Step3["Step 3: Terraform Plan & Apply\n(Provision with automation baked in)"]
    Step3 --> Step4["Step 4: Verify Auditor CSV\n(Generate final signed proof)"]
```

### Step 1: Confirm Off-Peak Windows & Asset Names
* Open [`AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv`](./AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv).
* Confirm that **02:00 UTC** is the optimal off-peak window for your team's European and US vehicle appraisal intake.

### Step 2: Integrate Method A Templates into `infra/`
When creating new environments or updating existing modules, use the validated templates from [`CIS11Files/CIS_11.2/terraform/`](./terraform/):
1. **Cloud SQL:** Copy [`cloud_sql_automated_backups.tf`](./terraform/cloud_sql_automated_backups.tf) block into `infra/sql.tf` (already present in your repo!).
2. **Cloud Storage:** Ensure all new persistent buckets include the `versioning { enabled = true }` and `soft_delete_policy` blocks from [`gcs_continuous_versioning.tf`](./terraform/gcs_continuous_versioning.tf).
3. **Qdrant Vector VM:** When provisioning the Qdrant VM disk, attach the daily snapshot policy from [`qdrant_snapshot_schedule.tf`](./terraform/qdrant_snapshot_schedule.tf).
4. **Failure Alerting:** Add [`backup_failure_alerting.tf`](./terraform/backup_failure_alerting.tf) and specify your team's notification channel ID.

### Step 3: Run Terraform Plan & Apply
```powershell
cd d:\appraiso-demo\infra
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 4: Run the Auditor Proof Verifier
Run the verification script to generate your updated auditor CSV:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.2\scripts\verify_cis_11_2_baseline.ps1"
```
*Outputs: `CIS_11_2_AUDITOR_EVIDENCE.csv` (`PASS=18, FAIL=0`).*

---

## 4. Ready-to-Execute Commands (Run Anytime Locally)

### A. Re-Run Auditor Proof CSV Generator
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.2\scripts\verify_cis_11_2_baseline.ps1"
```

### B. Regenerate Word (.docx) & Printable HTML Deliverables
```powershell
python "d:\appraiso-demo\CIS11Files\CIS_11.2\generate_cis11_2_standalone_doc.py"
```

### C. Validate Terraform Templates Offline
```powershell
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.2\terraform" validate
```
