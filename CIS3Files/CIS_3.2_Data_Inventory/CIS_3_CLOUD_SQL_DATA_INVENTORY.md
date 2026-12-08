# CIS Controls v8.1 — Cloud SQL Data Inventory & Security Controls (CIS 3.2, 3.3, 3.4, 3.7, 3.10, 3.11)

**Scope:** Cloud SQL for Microsoft SQL Server (`appraiso-sql-prod` / `appraiso-sql-dev`)  
**Network Status:** Private IP Only (No Public IP route to the internet)  
**Overall Database Classification:** **Confidential**

---

## 1. 1-Page Sensitive Table Inventory (CIS Safeguard 3.2)

Auditors do not require an inventory of every internal configuration flag or lookup table. Per the **MSXI Appraiso Data Classification Register v1.2 (Section 6)**, only tables holding **Personal Data (PII)** or **Confidential Appraisal Data** are in scope:

| Category ID | Logical Name | Specific SQL Table | Sensitive Fields Present | Classification Tier (CIS 3.7) | Retention Min / Max (CIS 3.4) | Retention Trigger Event |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **DC-02** | **Dealer Identity** | `dbo.DealerUsers` | `UserEmail`, `FullName`, `PasswordHash`, `LastLoginIP` | **Confidential (PII)** | Active Dealer Contract + 90 Days logs | Dealer account deactivation or contract termination |
| **DC-04** | **Appraisal Workflow** | `dbo.AppraisalJobs` | `AppraisalId`, `VIN`, `AssignedDealerId`, `Notes` | **Confidential** | 6 Years (2190 Days) | Date appraisal transaction marked complete in Appraiso |
| **DC-18** | **Dealer Directory** | `dbo.Dealers` | `DealerName`, `ContactName`, `Phone`, `Address` | **Confidential (PII)** | Active Program Duration + 2 Years | OEM dealer program termination |
| **DC-22** | **Auditor Directory** | `dbo.AuditorStaff` | `AuditorEmail`, `EmployeeName`, `Phone` | **Confidential (PII)** | Active Employment Duration | Auditor contract expiration / departure |
| **DC-16** | **System Reference** | `dbo.Lookup_*` | None (Dropdown codes, status types, zip codes) | **Internal** | Application Lifetime | Purged on app decommissioning |

---

## 2. CIS & GCP Benchmark Control Mapping for Cloud SQL

| Benchmark / Safeguard | Security Control | Terraform Implementation | Compliance Status |
| :--- | :--- | :--- | :---: |
| **CIS 3.3 / GCP 6.7** | **No Public IP (Private Network Only)** | `ipv4_enabled = false`<br>`private_network = var.vpc_network_id` | **PASS (LOCKED)** |
| **CIS 3.10 / GCP 6.4** | **Enforce TLS/SSL Encryption in Transit** | `ssl_mode = "ENCRYPTED_ONLY"` | **PASS** |
| **CIS 3.4 / GCP 6.9** | **Accidental Deletion Protection** | `deletion_protection = true` | **PASS** |
| **CIS 3.4 / DC-10** | **Automated Backups & Point-in-Time Recovery** | `backup_configuration { enabled = true, point_in_time_recovery_enabled = true, retained_backups = 30 }` | **PASS (30 DAYS)** |
| **CIS 3.3 / GCP 6.3.2** | **Cross DB Ownership Chaining Disabled** | `database_flags { name = "cross db ownership chaining", value = "off" }` | **PASS** |
| **CIS 3.3 / GCP 6.3.7** | **Contained Database Authentication Disabled** | `database_flags { name = "contained database authentication", value = "off" }` | **PASS** |
| **CIS 3.11** | **Encryption at Rest** | Default Google-Managed KMS (AES-256) | **PASS** |
| **CIS 3.2 & CIS 3.7** | **Classification & Inventory Labels** | `user_labels = { data_class = "confidential", category_id = "dc-04", public_access = "no" }` | **PASS** |

---

## 3. How to Execute Audit Proof Verification

When the auditor requests live proof from Google Cloud:

### In Windows PowerShell:
```powershell
.\validate_cis_sql.ps1 -ProjectId YOUR_PROJECT_ID -InstanceName YOUR_SQL_INSTANCE
```

### In Linux / Google Cloud Shell:
```bash
chmod +x validate_cis_sql.sh
./validate_cis_sql.sh YOUR_PROJECT_ID YOUR_SQL_INSTANCE
```

Both scripts automatically generate:
* `CIS_3_SQL_Evidence_<TIMESTAMP>.json` (Machine-readable export)
* `CIS_3_SQL_Evidence_<TIMESTAMP>.csv` (Excel-safe auditor proof)
* Auto-uploads to `gs://YOUR_PROJECT_ID-appraiso-evidence-dev/cis-evidence/`
