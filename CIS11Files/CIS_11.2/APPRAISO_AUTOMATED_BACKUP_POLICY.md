# Appraiso Enterprise Automated Backup Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 11.2 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-11.2` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard |
| **Effective Date** | November 13, 2026 |
| **Next Review Date** | November 13, 2027 (Annual Review Cadence) |
| **Document Owner** | Head of Cloud Security & Platform Engineering |
| **Target Scope** | All Appraiso GCP Workload Projects (`newaiproject-510015`, NPD `smart-audit-engine-npd`, QA `smart-audit-engine-qa`, PROD `smart-audit-engine-prd`) |

---

## 1. Purpose & Objective

This policy formally establishes Appraiso's **Automated Backup Operations** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.2 — Perform Automated Backups, IG1)**.

> **CIS Safeguard 11.2 Requirement:**  
> *"Perform automated backups of in-scope enterprise assets. Run backups on a predefined schedule, at a minimum of weekly, or more frequently based on the sensitivity of the data."*

The objectives of this policy are to:
1. Guarantee that **all in-scope persistent data assets are backed up automatically** through cloud-native engines or Infrastructure as Code (Terraform), completely eliminating reliance on manual human intervention.
2. Establish formal **predefined schedules** (Daily at 02:00 UTC for databases and VMs; Real-Time Continuous for object stores and secrets).
3. Ensure automated **failure alerting and health monitoring** so backup issues are detected and remediated immediately.

---

## 2. Automated Backup Schedule Standards by Asset Category

In accordance with data classification and recovery time objectives established in `POL-SEC-CIS-11.1`, Appraiso enforces the following automated backup schedules:

### 2.1 Relational Databases: Cloud SQL (MS SQL Server)
* **In-Scope Data:** `dbo.DealerUsers` (PII), `dbo.Dealers`, `dbo.AppraisalJobs`, `dbo.AIAnalysisDetails`, `dbo.AuditorStaff`.
* **Schedule & Time:** **Daily Automated at 02:00 UTC** (off-peak hours for European and US operations).
* **Automation Mechanism:** Native Google Cloud SQL Automated Backup Engine managed via Terraform (`infra/sql.tf`).
* **Retention:** **30 Automated Backups** retained rolling forward.
* **Point-in-Time Recovery (PITR):** **Enabled (7-day continuous transaction log archiving)**, allowing restoration to any exact second within the last 7 days.
* **Deletion Protection:** Hardened in code (`deletion_protection = true`) to prevent accidental destruction.

### 2.2 Object Storage: Cloud Storage (GCS) Buckets
* **In-Scope Buckets:** Vehicle evidence (`gs://${PROJECT}-appraiso-evidence-${ENV}`, `smart-audit-multimedia-*`), Signed PDF reports (`audit_signed_bucket*`), OEM guided docs (`daf_*`, `ford_italy_*`, `volvo_*`), and Terraform state (`gs://${PROJECT}-tfstate`).
* **Schedule:** **Continuous (Real-Time)** on every object write, update, or delete.
* **Automation Mechanism:** Native Google Cloud Storage **Object Versioning** + **Soft Delete Policy (7 days / 604,800s)**.
* **Retention:** Active object duration + 30 to 90 days for noncurrent versions (managed via automated GCS lifecycle rules) + 7 days soft-delete recovery window.

### 2.3 AI Vector Database: Qdrant Vector DB on Compute Engine
* **In-Scope Asset:** Qdrant Vector DB persistent data disk (`pd-ssd`, `DC-05`).
* **Schedule & Time:** **Daily Automated at 02:00 UTC**.
* **Automation Mechanism:** Google Cloud Compute Resource Policy (`google_compute_resource_policy`) snapshot schedule attached directly to the persistent disk on Day 1.
* **Retention:** **30 Days of automated daily snapshots** rolling forward (`on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"`).
* **Secondary Collection Backup:** Qdrant collection export snapshots pushed daily to dedicated GCS backup buckets (`npdqdrant-backup`, `prod-qdrant-backup`).

### 2.4 Secrets & Infrastructure-as-Code Configuration
* **In-Scope Assets:** Secret Manager secrets (`projects/${PROJECT}/secrets/appraiso-*`, `DC-08`), Terraform Remote State (`DC-11`), and GitHub repository (`SnehaMadhuriJangam/appraisoterraform`).
* **Schedule:** **Continuous (Real-Time)** upon every commit, state lock release, or secret write.
* **Automation Mechanism:** Secret Manager version history + GCS versioning + Git distributed commit log.

---

## 3. Predefined Schedule & Frequency Matrix Summary

| Data Asset | Sensitivity | Frequency | Start Time | Retention | Automation Engine |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Cloud SQL Database** | Restricted (PII) / Confidential | **Daily** | 02:00 UTC | 30 Backups + 7d PITR | Cloud SQL Backup Service |
| **Evidence Media Buckets** | Confidential | **Continuous** | Real-Time | 365d + 30d versions + 7d soft-delete | GCS Object Versioning |
| **Signed PDF Reports** | Confidential | **Continuous** | Real-Time | 6 Years + 90d versions + 7d soft-delete | GCS Object Versioning |
| **Qdrant Vector VM Disk** | Confidential | **Daily** | 02:00 UTC | 30 Days Snapshots | GCE Disk Snapshot Schedule |
| **Qdrant GCS Backup** | Confidential | **Daily** | 03:00 UTC | 90 Days | Scheduled API Snapshot to GCS |
| **Cloud SQL Export GCS** | Confidential | **Weekly / Daily** | 03:30 UTC | 90 Days | Cloud SQL Export to GCS |
| **Secret Manager Secrets** | Restricted | **Continuous** | Real-Time | Permanent Active + Prior Versions | Secret Manager Versions |
| **Terraform Remote State** | Internal | **Continuous** | Real-Time | 30d noncurrent versions + 7d soft-delete | GCS Object Versioning |

---

## 4. Automated Backup Failure Alerting & Monitoring

Under CIS 11.2, automation must be accompanied by automated monitoring so failures do not go unnoticed:

1. **Cloud SQL Backup Failure Alert:**
   * A Cloud Monitoring Alert Policy (`appraiso-cloudsql-backup-failure-alert`) is configured to listen for Cloud Audit log events where `cloudaudit.googleapis.com` records a failed `cloudsql.instances.backupRun` or `cloudsql.instances.export` operation.
   * Notifications are dispatched to the DevOps / Platform on-call notification channel within **15 minutes** of failure.
2. **Compute Engine Disk Snapshot Failure Alert:**
   * Monitored via Google Cloud Monitoring metric `compute.googleapis.com/disk/snapshot_schedule_policy_status`.
   * Alerts trigger if any scheduled snapshot enters an error state.
3. **Cloud Storage Write & Mutation Telemetry:**
   * Cloud Audit Data Access logs capture GCS object modifications. Storage API 4xx/5xx error rates are monitored through Cloud Monitoring.

---

## 5. Day-1 Infrastructure Implementation Standard (Method A)

Appraiso enforces **Method A (Terraform Day-1 Provisioning)**:
* No database instance, stateful persistent disk, or business bucket may be provisioned through the Google Cloud Console without automated backup configurations declared in Terraform.
* All standardized Terraform modules are maintained under [`CIS11Files/CIS_11.2/terraform/`](./terraform/):
  * `cloud_sql_automated_backups.tf`: Pre-configured with daily 02:00 UTC backups, 30 retained count, 7-day PITR, deletion protection.
  * `gcs_continuous_versioning.tf`: Pre-configured with versioning, 7-day soft delete, lifecycle rules.
  * `qdrant_snapshot_schedule.tf`: Pre-configured with daily snapshot policy attachment.
  * `backup_failure_alerting.tf`: Pre-configured Cloud Monitoring alerts for failed backup runs.

---

## 6. Roles & Responsibilities

| Role | Operational Responsibilities |
| :--- | :--- |
| **Platform Engineering** | Maintains Day-1 Terraform templates; ensures every newly provisioned stateful resource attaches automated backup configs. |
| **Database Administrator (DBA)** | Reviews automated daily Cloud SQL backup execution; verifies PITR transaction log continuity; investigates backup alerts. |
| **Cloud Security Lead** | Audits automated backup configurations across DEV, NPD, QA, and PROD; reviews annual sign-off records (`ANNUAL_REVIEW_RECORD.md`). |

---

## 7. Annual Review & Maintenance Mandate

In strict compliance with CIS Control 11:
1. This policy and the associated [`AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv`](./AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv) must be formally reviewed at least once every **12 months**.
2. Any introduction of a new stateful storage engine (e.g., secondary vector database, distributed cache) triggers an immediate update to this document.
3. Review outcomes are logged in [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md).
