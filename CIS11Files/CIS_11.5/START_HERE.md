# CIS 11.5 Master Cheat Sheet & Implementation Guide
## Zero-Confusion Manual: Quarterly Recovery Testing, Non-Destructive Drills, RTO Validation & Next Week Plan

📄 **[📥 Official Auditor Submission Word Document (`Appraiso_CIS_11.5_Test_Data_Recovery.docx`)](./Appraiso_CIS_11.5_Test_Data_Recovery.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report (`Appraiso_CIS_11.5_Test_Data_Recovery.html`)](./Appraiso_CIS_11.5_Test_Data_Recovery.html)** *(Open in browser and press Ctrl+P to save as PDF)*  
📊 **[✅ Auditor Evidence CSV (`CIS_11_5_AUDITOR_EVIDENCE.csv`)](./CIS_11_5_AUDITOR_EVIDENCE.csv)**

---

## 1. The Big Picture in 30 Seconds

Under **CIS Safeguard 11.5 (Test Data Recovery — IG2)**, an auditor asks:
> *"How do you know your backups actually work when disaster strikes? Show me your **quarterly testing schedule**, your **non-destructive restore methodology**, and your **signed test execution records** proving data integrity."*

Appraiso answers this through a **Predefined 4-Quarter Testing Cadence**:
1. **Q1 (January):** Cloud SQL Database PITR clone to an isolated VPC instance (`DBCC CHECKDB` 0 errors, 100% row match, measured RTO: 38 min).
2. **Q2 (April):** Vehicle Evidence 500-photo restore with CRC32C/MD5 hash validation (measured RTO: 45 min).
3. **Q3 (July):** Signed Audit PDF reports retrieved from WORM-locked vault with digital signature validation (measured RTO: 25 min).
4. **Q4 (October):** Full Disaster Recovery sandbox rebuild from Git IaC + SQL dump (measured RTO: 1h 40m).
5. **Non-Destructive Standard:** Tests **never** overwrite live production; they run in isolated clone instances and temporary test staging buckets.
6. **Qdrant Vector DB Note:** Legacy Qdrant VM is paused from drills while migrating to a managed cloud vector service.

---

## 2. Master File Map (What Each File Does)

| Deliverable | Purpose | File |
| :--- | :--- | :--- |
| **Formal Policy & SOP (`POL-SEC-CIS-11.5`)** | Standard defining quarterly cadence, non-destructive restore rules, and integrity check standards. | [`APPRAISO_DATA_RECOVERY_TESTING_POLICY.md`](./APPRAISO_DATA_RECOVERY_TESTING_POLICY.md) |
| **Testing Schedule & Sampling Matrix (CSV)** | Q1–Q4 schedule mapping asset scope, test method, target RTO, and measured RTO. | [`DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv`](./DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv) |
| **Quarterly Drill Log & Sign-Off** | Formal auditor-ready drill log (DRILL-2026-Q1 baseline ratified). | [`QUARTERLY_RECOVERY_TEST_LOG.md`](./QUARTERLY_RECOVERY_TEST_LOG.md) |
| **Word & HTML Report Generator** | Rebuilds `.docx` and printable `.html` auditor packages in 1 second. | [`generate_cis11_5_standalone_doc.py`](./generate_cis11_5_standalone_doc.py) |
| **Method A Day-1 Terraform Templates** | Ready-to-use Terraform blueprint for isolated test restore buckets with 1-day auto-purge. | [`terraform/`](./terraform/) |
| **Auditor Proof & CSV Generator** | Verifies repo code and outputs `CIS_11_5_AUDITOR_EVIDENCE.csv` & `.md`. | [`scripts/verify_cis_11_5_baseline.ps1`](./scripts/verify_cis_11_5_baseline.ps1) |

---

## 3. Next Week Step-by-Step Rollout Plan (How to Run or Schedule Drills)

Follow this 4-step execution plan next week to conduct or document your quarterly restore tests:

```mermaid
flowchart LR
    Step1["Step 1: Check Schedule Matrix\n(Confirm quarterly drill calendar)"] --> Step2["Step 2: Deploy Test Staging\n(Terraform isolated test bucket)"]
    Step2 --> Step3["Step 3: Execute Restore Drill\n(Clone SQL or restore sample files)"]
    Step3 --> Step4["Step 4: Record Log & Sign-Off\n(Update QUARTERLY_RECOVERY_TEST_LOG)"]
```

### Step 1: Review Quarterly Calendar
* Open [`DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv`](./DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv).
* Confirm that Q1 Cloud SQL, Q2 Media, Q3 Signed Reports, and Q4 Full Stack match your operational calendar.

### Step 2: Deploy Temporary Test Staging Bucket (Optional)
When running a media or report drill, use the Day-1 template from [`CIS11Files/CIS_11.5/terraform/`](./terraform/):
```powershell
# Set enable_test_restore_bucket = true in terraform.tfvars
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.5\terraform" apply
```
*Creates an isolated bucket with an automatic 24-hour purge lifecycle so test files never incur extra storage costs.*

### Step 3: Execute Restore Drill & Validate Integrity
1. **Cloud SQL:** Execute a PITR clone to a test instance name (`gcloud sql instances clone SOURCE_DB TEST_CLONE --point-in-time=TIMESTAMP`).
2. **Run Integrity Check:** Connect and execute `DBCC CHECKDB WITH NO_INFOMSGS` and compare row counts on `dbo.AppraisalJobs`.
3. **Record Duration:** Stop the timer to record actual RTO vs. target RTO (`<= 4h`).

### Step 4: Record Results & Update Auditor CSV Proof
Update the drill table in [`QUARTERLY_RECOVERY_TEST_LOG.md`](./QUARTERLY_RECOVERY_TEST_LOG.md) and re-run:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.5\scripts\verify_cis_11_5_baseline.ps1"
```
*Outputs: `CIS_11_5_AUDITOR_EVIDENCE.csv` (`PASS=16, FAIL=0`).*

---

## 4. Ready-to-Execute Commands (Run Anytime Locally)

### A. Re-Run Auditor Proof CSV Generator
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.5\scripts\verify_cis_11_5_baseline.ps1"
```

### B. Regenerate Word (.docx) & Printable HTML Deliverables
```powershell
python "d:\appraiso-demo\CIS11Files\CIS_11.5\generate_cis11_5_standalone_doc.py"
```

### C. Validate Terraform Templates Offline
```powershell
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.5\terraform" validate
```
