# CIS Safeguard 11.1 - Auditor Proof & Repository Baseline Report

- **Generated (UTC):** `2026-11-20T14:27:08Z`
- **Implementation Approach:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)
- **Verification Summary:** PASS = **19** | FAIL = **0**
- **Auditor CSV Report:** [`CIS_11_1_AUDITOR_EVIDENCE.csv`](./CIS_11_1_AUDITOR_EVIDENCE.csv)

## Verified Auditor Proof Controls

| CIS Requirement | Category | Control Check | Source | Status | Proof Details |
| :--- | :--- | :--- | :--- | :---: | :--- |
| CIS 11.1 - Written Process | Governance Policy | Policy Covers Scope of Data Recovery Activities | `APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md` | **PASS** | Explicit in-scope persistent assets and out-of-scope rebuild-only assets documented. |
| CIS 11.1 - Prioritization | Governance Policy | Policy Defines Tiered Restore Sequence & RTO/RPO | `APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md` | **PASS** | Tier 0 -> Tier 3 restore sequence with RTO (<=1h to <=24h) and RPO (0 to <=72h) targets defined. |
| CIS 11.1 - Backup Security | Governance Policy | Policy Defines Encryption, Access Isolation & Deletion Protection | `APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md` | **PASS** | Backup encryption, PAP/UBLA lockdown, least privilege, and clean-state restore checks defined. |
| CIS 11.1 - Annual Review | Governance Record | Annual Review & Leadership Approval Record | `ANNUAL_REVIEW_RECORD.md` | **PASS** | Cycle 1 baseline ratified with 12-month review cadence and architecture-change triggers. |
| CIS 11.1 - Asset Inventory | Scope & Priority Matrix | Asset-by-Asset Recovery Scope & RTO/RPO Matrix | `DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv` | **PASS** | 17 total entries (16 in-scope Appraiso DB, GCS, Qdrant, Secret, and IaC assets). |
| CIS 11.1 - Auditor Deliverables | Documentation Package | Official Auditor Word Document (.docx) | `Appraiso_CIS_11.1_Data_Recovery_Process.docx` | **PASS** | Present and non-empty |
| CIS 11.1 - Auditor Deliverables | Documentation Package | Printable HTML / PDF Report (.html) | `Appraiso_CIS_11.1_Data_Recovery_Process.html` | **PASS** | Present and non-empty |
| CIS 11.1 - Auditor Deliverables | Documentation Package | Start Here Master Guide | `START_HERE.md` | **PASS** | Present and non-empty |
| CIS 11.1 - Auditor Deliverables | Documentation Package | Restore & Drill Checklist Template | `templates\INCIDENT_RESTORE_DRILL_TEMPLATE.md` | **PASS** | Present and non-empty |
| CIS 11.1 - Tier 1 Recovery | Existing Infra (Terraform) | Cloud SQL Automated Backups, 7d PITR & 30d Retention | `infra/sql.tf` | **PASS** | Automated backups + 7-day PITR + 30 retained backups configured. |
| CIS 11.1 - Backup Security | Existing Infra (Terraform) | Cloud SQL Deletion Protection & Private SSL Encryption | `infra/sql.tf` | **PASS** | deletion_protection enabled (default true) and ssl_mode = ENCRYPTED_ONLY. |
| CIS 11.1 - Tier 2 Recovery | Existing Infra (Terraform) | GCS Object Versioning & 7-Day Soft Delete | `infra/storage.tf` | **PASS** | Versioning on evidence bucket and 604800s (7-day) soft-delete on evidence & quarantine buckets. |
| CIS 11.1 - Backup Security | Existing Infra (Terraform) | GCS Public Access Prevention, UBLA & Least-Privilege Runtime IAM | `infra/storage.tf` | **PASS** | PAP=enforced, UBLA=true, runtime SA restricted to objectViewer/objectCreator (no admin/delete). |
| CIS 11.1 - Tier 0 Recovery | Existing Infra (Terraform) | Secret Manager Versioning & Multi-Region Auto Replication | `infra/secrets.tf` | **PASS** | Secret Manager secrets configured with automatic replication and secretAccessor least privilege. |
| CIS 11.1 - Day-1 IaC Templates | Method A Terraform | Cloud SQL Day-1 Recovery Template | `terraform/cloud_sql.tf` | **PASS** | Template present with CIS 11.1 recovery settings baked in. |
| CIS 11.1 - Day-1 IaC Templates | Method A Terraform | GCS Persistent Buckets Day-1 Recovery Template | `terraform/gcs_buckets.tf` | **PASS** | Template present with CIS 11.1 recovery settings baked in. |
| CIS 11.1 - Day-1 IaC Templates | Method A Terraform | Qdrant VM Daily Disk Snapshot & Backup Bucket Template | `terraform/qdrant_compute.tf` | **PASS** | Template present with CIS 11.1 recovery settings baked in. |
| CIS 11.1 - Day-1 IaC Templates | Method A Terraform | Isolated Recovery Vault Bucket Template | `terraform/recovery_vault.tf` | **PASS** | Template present with CIS 11.1 recovery settings baked in. |
| CIS 11.1 - Day-1 IaC Templates | Method A Terraform | Terraform Variables & Example Inputs | `terraform/variables.tf` | **PASS** | Template present with CIS 11.1 recovery settings baked in. |
