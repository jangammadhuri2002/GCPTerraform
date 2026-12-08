# CIS Safeguard 11.2 - Automated Backup Proof & Baseline Report

- **Generated (UTC):** `2026-11-13T14:06:11Z`
- **Safeguard:** CIS Safeguard 11.2 (Perform Automated Backups - IG1)
- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)
- **Verification Summary:** PASS = **18** | FAIL = **0**
- **Auditor CSV Report:** [`CIS_11_2_AUDITOR_EVIDENCE.csv`](./CIS_11_2_AUDITOR_EVIDENCE.csv)

## Verified Auditor Proof Controls

| CIS Requirement | Category | Control Check | Source | Status | Proof Details |
| :--- | :--- | :--- | :--- | :---: | :--- |
| CIS 11.2 - Automation | Policy & Schedule Standard | Automated Execution Enforced (Zero Manual Dependency) | `APPRAISO_AUTOMATED_BACKUP_POLICY.md` | **PASS** | Policy mandates automated backups without manual intervention. |
| CIS 11.2 - Predefined Schedule | Policy & Schedule Standard | Predefined Daily Schedule at 02:00 UTC (Exceeds Weekly Minimum) | `APPRAISO_AUTOMATED_BACKUP_POLICY.md` | **PASS** | Daily automated backup at 02:00 UTC off-peak defined for Cloud SQL & Qdrant VM. |
| CIS 11.2 - Failure Alerting | Policy & Schedule Standard | Automated Failure Alerting Defined (Cloud Monitoring) | `APPRAISO_AUTOMATED_BACKUP_POLICY.md` | **PASS** | Failure alert policies defined with 15-minute SLA notification. |
| CIS 11.2 - Annual Review | Governance Record | Annual Review & Sign-Off Record Present | `ANNUAL_REVIEW_RECORD.md` | **PASS** | Cycle 1 baseline ratified with 12-month review cadence. |
| CIS 11.2 - Schedule Inventory | Schedule Matrix | Asset-by-Asset Automated Schedule & Retention Matrix | `AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv` | **PASS** | 16 total entries (16 running Daily or Continuous automated backups). |
| CIS 11.2 - Auditor Deliverables | Documentation Package | Official Auditor Word Document (.docx) | `Appraiso_CIS_11.2_Perform_Automated_Backups.docx` | **PASS** | Present and non-empty |
| CIS 11.2 - Auditor Deliverables | Documentation Package | Printable HTML / PDF Report (.html) | `Appraiso_CIS_11.2_Perform_Automated_Backups.html` | **PASS** | Present and non-empty |
| CIS 11.2 - Auditor Deliverables | Documentation Package | Start Here Master Guide & Next Week Plan | `START_HERE.md` | **PASS** | Present and non-empty |
| CIS 11.2 - Database Automation | Existing Infra (Terraform) | Cloud SQL Automated Daily Backups Enabled | `infra/sql.tf` | **PASS** | backup_configuration.enabled = true in Cloud SQL resource. |
| CIS 11.2 - Database Retention | Existing Infra (Terraform) | Cloud SQL 30-Day Backup Retention Enforced | `infra/sql.tf` | **PASS** | retained_backups = 30 configured. |
| CIS 11.2 - Continuous Protection | Existing Infra (Terraform) | Cloud SQL 7-Day Point-in-Time Recovery (PITR) | `infra/sql.tf` | **PASS** | Continuous transaction log archiving enabled (PITR). |
| CIS 11.2 - Storage Automation | Existing Infra (Terraform) | GCS Object Versioning (Continuous Automated Backup) | `infra/storage.tf` | **PASS** | versioning.enabled = true on evidence bucket. |
| CIS 11.2 - Storage Protection | Existing Infra (Terraform) | GCS 7-Day Soft Delete Policy (604,800s) | `infra/storage.tf` | **PASS** | 604,800s soft delete window on evidence & quarantine buckets. |
| CIS 11.2 - Secret Automation | Existing Infra (Terraform) | Secret Manager Automated Versioning & Replication | `infra/secrets.tf` | **PASS** | Secret Manager auto replication and immutable version history active. |
| CIS 11.2 - Day-1 IaC Templates | Method A Terraform | Cloud SQL Daily 02:00 UTC Automated Backup Template | `terraform/cloud_sql_automated_backups.tf` | **PASS** | Template present with CIS 11.2 automated schedule baked in. |
| CIS 11.2 - Day-1 IaC Templates | Method A Terraform | GCS Continuous Versioning & Soft Delete Template | `terraform/gcs_continuous_versioning.tf` | **PASS** | Template present with CIS 11.2 automated schedule baked in. |
| CIS 11.2 - Day-1 IaC Templates | Method A Terraform | Qdrant VM Daily Snapshot Schedule Attachment Template | `terraform/qdrant_snapshot_schedule.tf` | **PASS** | Template present with CIS 11.2 automated schedule baked in. |
| CIS 11.2 - Day-1 IaC Templates | Method A Terraform | Automated Backup Failure Cloud Monitoring Alert Template | `terraform/backup_failure_alerting.tf` | **PASS** | Template present with CIS 11.2 automated schedule baked in. |
