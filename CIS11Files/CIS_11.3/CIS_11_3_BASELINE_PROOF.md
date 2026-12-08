# CIS Safeguard 11.3 - Backup Data Protection Proof & Baseline Report

- **Generated (UTC):** `2026-11-13T14:12:27Z`
- **Safeguard:** CIS Safeguard 11.3 (Protect Recovery Data - IG1)
- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)
- **Verification Summary:** PASS = **17** | FAIL = **0**
- **Auditor CSV Report:** [`CIS_11_3_AUDITOR_EVIDENCE.csv`](./CIS_11_3_AUDITOR_EVIDENCE.csv)

## Verified Auditor Proof Controls

| CIS Requirement | Category | Control Check | Source | Status | Proof Details |
| :--- | :--- | :--- | :--- | :---: | :--- |
| CIS 11.3 - Cryptographic Protection | Policy & Protection Standard | FIPS 140-2 AES-256 at Rest & TLS 1.2+ in Transit Enforced | `APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md` | **PASS** | Policy mandates AES-256 encryption at rest and TLS 1.2+ in transit. |
| CIS 11.3 - Access Isolation | Policy & Protection Standard | Runtime SA Denied Backup Delete & Admin Privileges | `APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md` | **PASS** | Separation of duties documented; runtime SA prohibited from deleting backups. |
| CIS 11.3 - Perimeter Lockdown | Policy & Protection Standard | Public Access Block & UBLA Enforced on Backup Stores | `APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md` | **PASS** | Zero public exposure standard documented. |
| CIS 11.3 - Annual Review | Governance Record | Annual Review & Sign-Off Record Present | `ANNUAL_REVIEW_RECORD.md` | **PASS** | Cycle 1 baseline ratified with 12-month review cadence. |
| CIS 11.3 - Protection Inventory | Protection Matrix | Asset-by-Asset Protection Matrix (Encryption, IAM, PAP) | `BACKUP_DATA_PROTECTION_MATRIX.csv` | **PASS** | 10 total entries (10 protected with AES-256 / KMS encryption). |
| CIS 11.3 - Auditor Deliverables | Documentation Package | Official Auditor Word Document (.docx) | `Appraiso_CIS_11.3_Protect_Recovery_Data.docx` | **PASS** | Present and non-empty |
| CIS 11.3 - Auditor Deliverables | Documentation Package | Printable HTML / PDF Report (.html) | `Appraiso_CIS_11.3_Protect_Recovery_Data.html` | **PASS** | Present and non-empty |
| CIS 11.3 - Auditor Deliverables | Documentation Package | Start Here Master Guide & Next Week Plan | `START_HERE.md` | **PASS** | Present and non-empty |
| CIS 11.3 - Database In-Transit Encryption | Existing Infra (Terraform) | Cloud SQL Enforces SSL Mode ENCRYPTED_ONLY | `infra/sql.tf` | **PASS** | ssl_mode = ENCRYPTED_ONLY in Cloud SQL ip_configuration. |
| CIS 11.3 - Database Perimeter Protection | Existing Infra (Terraform) | Cloud SQL Public IPv4 Disabled (Private VPC Only) | `infra/sql.tf` | **PASS** | ipv4_enabled = false in Cloud SQL ip_configuration. |
| CIS 11.3 - Accidental Deletion Protection | Existing Infra (Terraform) | Cloud SQL Deletion Protection Enforced | `infra/sql.tf` | **PASS** | deletion_protection enabled on Cloud SQL instance. |
| CIS 11.3 - Bucket Perimeter Lockdown | Existing Infra (Terraform) | GCS Public Access Prevention Enforced | `infra/storage.tf` | **PASS** | public_access_prevention = enforced on persistent buckets. |
| CIS 11.3 - Uniform IAM Enforcement | Existing Infra (Terraform) | GCS Uniform Bucket-Level Access Enforced | `infra/storage.tf` | **PASS** | uniform_bucket_level_access = true on persistent buckets. |
| CIS 11.3 - IAM Least Privilege | Existing Infra (Terraform) | Runtime SA Denied Storage Admin / Delete Rights | `infra/storage.tf` | **PASS** | Runtime SA restricted to objectViewer/objectCreator; no admin/delete roles. |
| CIS 11.3 - Day-1 IaC Templates | Method A Terraform | Hardened Recovery Buckets Template (PAP, UBLA, Soft-Delete) | `terraform/hardened_recovery_buckets.tf` | **PASS** | Template present with CIS 11.3 protection settings baked in. |
| CIS 11.3 - Day-1 IaC Templates | Method A Terraform | Backup IAM Least Privilege & Separation of Duties Template | `terraform/backup_iam_protection.tf` | **PASS** | Template present with CIS 11.3 protection settings baked in. |
| CIS 11.3 - Day-1 IaC Templates | Method A Terraform | Cloud SQL Private Encryption & Deletion Protection Template | `terraform/sql_backup_encryption.tf` | **PASS** | Template present with CIS 11.3 protection settings baked in. |
