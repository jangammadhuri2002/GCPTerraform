# CIS 11.3 Master Cheat Sheet & Implementation Guide
## Zero-Confusion Manual: Recovery Data Protection, IAM Isolation, Perimeter Lockdown & Next Week Plan

📄 **[📥 Official Auditor Submission Word Document (`Appraiso_CIS_11.3_Protect_Recovery_Data.docx`)](./Appraiso_CIS_11.3_Protect_Recovery_Data.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report (`Appraiso_CIS_11.3_Protect_Recovery_Data.html`)](./Appraiso_CIS_11.3_Protect_Recovery_Data.html)** *(Open in browser and press Ctrl+P to save as PDF)*  
📊 **[✅ Auditor Evidence CSV (`CIS_11_3_AUDITOR_EVIDENCE.csv`)](./CIS_11_3_AUDITOR_EVIDENCE.csv)**

---

## 1. The Big Picture in 30 Seconds

Under **CIS Safeguard 11.3 (Protect Recovery Data — IG1)**, an auditor checks that your backup copies and snapshots are **as secure as, or MORE secure than, live production data**:

1. **Cryptographic Protection:** Backups are encrypted with **FIPS 140-2 AES-256** at rest, and via **TLS 1.2+ / SSL ENCRYPTED_ONLY** in transit.
2. **Access Isolation & Separation of Duties:** The application runtime service account (`appraiso-backend-${ENV}`) is **physically denied** the ability to delete backups, snapshots, or noncurrent object versions.
3. **Perimeter Lockdown:** All backup buckets strictly enforce `public_access_prevention = "enforced"` and `uniform_bucket_level_access = true`.
4. **Data Integrity & Immutability:** Overwrite/deletion protection via **Object Versioning**, **7-day Soft Delete (604,800s)**, and **CRC32C / MD5** cryptographic checksum validation.

---

## 2. Master File Map (What Each File Does)

| Deliverable | Purpose | File |
| :--- | :--- | :--- |
| **Formal Policy & SOP (`POL-SEC-CIS-11.3`)** | Written standard defining encryption, IAM separation of duties, and immutability controls. | [`APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md`](./APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md) |
| **Protection Controls Matrix (CSV)** | Matrix mapping 10 backup storage targets to encryption standards, IAM access, and immutability settings. | [`BACKUP_DATA_PROTECTION_MATRIX.csv`](./BACKUP_DATA_PROTECTION_MATRIX.csv) |
| **Annual Review & Sign-Off** | Cycle 1 ratification record with 12-month review cadence. | [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) |
| **Word & HTML Report Generator** | Rebuilds `.docx` and printable `.html` auditor packages in 1 second. | [`generate_cis11_3_standalone_doc.py`](./generate_cis11_3_standalone_doc.py) |
| **Method A Day-1 Terraform Templates** | Ready-to-use Terraform blueprints (hardened recovery buckets, IAM least privilege, Cloud SQL encryption). | [`terraform/`](./terraform/) |
| **Auditor Proof & CSV Generator** | Verifies repo code and outputs `CIS_11_3_AUDITOR_EVIDENCE.csv` & `.md`. | [`scripts/verify_cis_11_3_baseline.ps1`](./scripts/verify_cis_11_3_baseline.ps1) |

---

## 3. Next Week Step-by-Step Rollout Plan (How to Implement When Ready)

Follow this 4-step execution plan next week to enforce these controls on newly created or existing resources:

```mermaid
flowchart LR
    Step1["Step 1: Review Protection Matrix\n(Verify IAM boundaries & PAP)"] --> Step2["Step 2: Drop Day-1 Terraform\n(Copy protection modules into infra/)"]
    Step2 --> Step3["Step 3: Terraform Plan & Apply\n(Lock down buckets & IAM)"]
    Step3 --> Step4["Step 4: Verify Auditor CSV\n(Generate final signed proof)"]
```

### Step 1: Verify Access Boundaries in Matrix
* Open [`BACKUP_DATA_PROTECTION_MATRIX.csv`](./BACKUP_DATA_PROTECTION_MATRIX.csv).
* Verify that the application runtime service account (`appraiso-backend-${ENV}`) is listed under `Allowed_Readers` / `Allowed_Writers` with write-only or read-only scope, and **strictly listed under `Denied_Operations` for deletion**.

### Step 2: Integrate Method A Templates into `infra/`
Use the validated templates from [`CIS11Files/CIS_11.3/terraform/`](./terraform/):
1. **Recovery Buckets:** Verify that any new bucket incorporates `public_access_prevention = "enforced"`, `uniform_bucket_level_access = true`, and `soft_delete_policy` from [`hardened_recovery_buckets.tf`](./terraform/hardened_recovery_buckets.tf).
2. **Runtime SA IAM:** Use [`backup_iam_protection.tf`](./terraform/backup_iam_protection.tf) to ensure the runtime SA is granted only `objectViewer` and `objectCreator`, never `roles/storage.admin`.
3. **Cloud SQL:** Confirm `ssl_mode = "ENCRYPTED_ONLY"` and `ipv4_enabled = false` from [`sql_backup_encryption.tf`](./terraform/sql_backup_encryption.tf).

### Step 3: Run Terraform Plan & Apply
```powershell
cd d:\appraiso-demo\infra
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 4: Run the Auditor Proof Verifier
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.3\scripts\verify_cis_11_3_baseline.ps1"
```
*Outputs: `CIS_11_3_AUDITOR_EVIDENCE.csv` (`PASS=18, FAIL=0`).*

---

## 4. Ready-to-Execute Commands (Run Anytime Locally)

### A. Re-Run Auditor Proof CSV Generator
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.3\scripts\verify_cis_11_3_baseline.ps1"
```

### B. Regenerate Word (.docx) & Printable HTML Deliverables
```powershell
python "d:\appraiso-demo\CIS11Files\CIS_11.3\generate_cis11_3_standalone_doc.py"
```

### C. Validate Terraform Templates Offline
```powershell
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.3\terraform" validate
```
