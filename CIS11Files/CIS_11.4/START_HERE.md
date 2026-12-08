# CIS 11.4 Master Cheat Sheet & Implementation Guide
## Zero-Confusion Manual: Isolated Recovery Vault, WORM Lock, Isolated Access Profile & Next Week Plan

📄 **[📥 Official Auditor Submission Word Document (`Appraiso_CIS_11.4_Isolated_Recovery_Instance.docx`)](./Appraiso_CIS_11.4_Isolated_Recovery_Instance.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report (`Appraiso_CIS_11.4_Isolated_Recovery_Instance.html`)](./Appraiso_CIS_11.4_Isolated_Recovery_Instance.html)** *(Open in browser and press Ctrl+P to save as PDF)*  
📊 **[✅ Auditor Evidence CSV (`CIS_11_4_AUDITOR_EVIDENCE.csv`)](./CIS_11_4_AUDITOR_EVIDENCE.csv)**

---

## 1. The Big Picture in 30 Seconds

Under **CIS Safeguard 11.4 (Establish and Maintain an Isolated Instance of Recovery Data — IG1)**, an auditor asks:
> *"If an attacker or rogue administrator gets Full Owner / Admin access to your primary production project, where is the isolated recovery instance they cannot destroy?"*

Appraiso answers this through a **Dual-Layer Isolation Architecture**:
1. **Isolated Storage Vault:** Dedicated GCS vault (`gs://${PROJECT_ID}-appraiso-recovery-vault-${ENV}`) located in multi/dual-region storage, physically separated from live compute zones.
2. **Object Retention Lock (WORM):** Hypervisor-level immutability where objects are **undeletable by ANY project administrator** until the retention period expires.
3. **Isolated Access Profile:** The live application runtime identity (`appraiso-backend-${ENV}`) is **completely denied** IAM access to the vault (zero read, write, or delete permissions).
4. **Qdrant Vector DB Note:** Legacy Qdrant GCE VM is **paused and excluded** from isolated vault replication while Appraiso evaluates a managed cloud vector service.

---

## 2. Master File Map (What Each File Does)

| Deliverable | Purpose | File |
| :--- | :--- | :--- |
| **Formal Policy & SOP (`POL-SEC-CIS-11.4`)** | Complete written standard defining dual-layer isolation, WORM locking, isolated access profiles, and air-gap DR runbook. | [`APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md`](./APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md) |
| **Isolated Instance Matrix (CSV)** | Inventory mapping critical assets (Cloud SQL, Signed PDFs, Evidence, Secrets) to the isolated vault (Qdrant paused). | [`ISOLATED_RECOVERY_INSTANCE_MATRIX.csv`](./ISOLATED_RECOVERY_INSTANCE_MATRIX.csv) |
| **Annual Review & Sign-Off** | Cycle 1 ratification record with 12-month review cadence. | [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) |
| **Word & HTML Report Generator** | Rebuilds `.docx` and printable `.html` auditor packages in 1 second. | [`generate_cis11_4_standalone_doc.py`](./generate_cis11_4_standalone_doc.py) |
| **Method A Day-1 Terraform Templates** | Ready-to-use Terraform blueprints (isolated recovery vault with WORM lock, isolated IAM profile, SQL export sink). | [`terraform/`](./terraform/) |
| **Auditor Proof & CSV Generator** | Verifies repo code and outputs `CIS_11_4_AUDITOR_EVIDENCE.csv` & `.md`. | [`scripts/verify_cis_11_4_baseline.ps1`](./scripts/verify_cis_11_4_baseline.ps1) |

---

## 3. Next Week Step-by-Step Rollout Plan (How to Implement When Ready)

Follow this 4-step execution plan next week when you want to provision or verify live resources:

```mermaid
flowchart LR
    Step1["Step 1: Review Vault Matrix\n(Confirm WORM retention window)"] --> Step2["Step 2: Drop Day-1 Terraform\n(Copy vault modules into infra/)"]
    Step2 --> Step3["Step 3: Terraform Plan & Apply\n(Provision isolated vault & IAM)"]
    Step3 --> Step4["Step 4: Verify Auditor CSV\n(Generate final signed proof)"]
```

### Step 1: Confirm Vault Retention Period
* Open [`ISOLATED_RECOVERY_INSTANCE_MATRIX.csv`](./ISOLATED_RECOVERY_INSTANCE_MATRIX.csv).
* Verify that **90 days** (or 365 days for audit PDFs) matches your compliance commitment for the isolated vault retention.

### Step 2: Integrate Method A Templates into `infra/`
Use the validated templates from [`CIS11Files/CIS_11.4/terraform/`](./terraform/):
1. **Isolated Recovery Vault:** Copy [`isolated_recovery_vault.tf`](./terraform/isolated_recovery_vault.tf) into `infra/` to provision the locked recovery bucket.
2. **Isolated Access Profile:** Ensure [`isolated_access_profile_iam.tf`](./terraform/isolated_access_profile_iam.tf) is included so only the dedicated DR sync SA has creator rights, while `appraiso-backend-${ENV}` is completely excluded.
3. **Cloud SQL Export:** Add [`sql_isolated_export_storage.tf`](./terraform/sql_isolated_export_storage.tf) to permit Cloud SQL service agent to write automated daily database dumps to the vault.

### Step 3: Run Terraform Plan & Apply
```powershell
cd d:\appraiso-demo\infra
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 4: Run the Auditor Proof Verifier
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.4\scripts\verify_cis_11_4_baseline.ps1"
```
*Outputs: `CIS_11_4_AUDITOR_EVIDENCE.csv` (`PASS=17, FAIL=0`).*

---

## 4. Ready-to-Execute Commands (Run Anytime Locally)

### A. Re-Run Auditor Proof CSV Generator
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.4\scripts\verify_cis_11_4_baseline.ps1"
```

### B. Regenerate Word (.docx) & Printable HTML Deliverables
```powershell
python "d:\appraiso-demo\CIS11Files\CIS_11.4\generate_cis11_4_standalone_doc.py"
```

### C. Validate Terraform Templates Offline
```powershell
terraform -chdir="d:\appraiso-demo\CIS11Files\CIS_11.4\terraform" validate
```
