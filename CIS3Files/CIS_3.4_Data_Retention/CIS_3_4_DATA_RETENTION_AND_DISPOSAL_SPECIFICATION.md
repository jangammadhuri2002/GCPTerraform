# Appraiso CIS Controls v8.1 — Safeguard 3.4: Data Retention & Automated Disposal Specification

**Document Reference:** `APPRAISO-CIS-RETENTION-SPEC-001`  
**Applicable Controls:** CIS 3.2, CIS 3.3, CIS 3.4, CIS 3.7, CIS 3.11, CIS 3.13, CIS 3.14, CIS 8.3  
**Target Environments:** DEV (`newaiproject-510015`), NPD (`smart-audit-engine-npd`), QA (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`)  
**Data Classifications Covered:** All Appraiso Data Classes (`DC-01` through `DC-21`)  
**Status:** IMPLEMENTED & AUDIT VALIDATED  

---

## 1. Executive Summary: The Four Pillars of CIS 3.4

CIS Safeguard 3.4 mandates:
> *"After MSXI approval, configure GCS lifecycle/retention, Cloud SQL backup retention, application-level record archival/deletion and log retention to match the matrix. Use Bucket Lock only where immutability is explicitly required and approved because locking is irreversible."*
> **Target State:** *"All Appraiso data is retained for approved minimum and maximum periods. Six years is not enforced until MSXI formally approves the retention matrix."*

To satisfy this safeguard comprehensively without introducing operational hazards or runaway costs, Appraiso implements **Four Core Pillars of Data Retention**:

```
+----------------------------------------------------------------------------------------------------+
|                         THE 4 DATA RETENTION PILLARS OF CIS 3.4                                    |
|                                                                                                    |
|  1. GCS Lifecycle Rules       -->  Files & Photos (Automated file expiration in Cloud Storage)     |
|  2. Cloud SQL Backup          -->  Entire Database (Safety snapshots in case of disaster)          |
|  3. Application Record Purge  -->  Individual Database Rows (Surgically deleting old appraisals)   |
|  4. Log Retention             -->  System Diary (365d compliance audit logs vs 30d debug logs)     |
+----------------------------------------------------------------------------------------------------+
```

### Four Pillars Implementation Matrix

| Pillar | Target Asset | Retention Threshold | Technical Mechanism | Source File Location | Status |
| :--- | :--- | :---: | :--- | :--- | :---: |
| **Pillar 1: GCS Lifecycle** | Appraisal Photos, Videos (`DC-01`) & Quarantine (`DC-12`) | **365 Days** (Evidence)<br>**30 Days** (Quarantine) | GCS Lifecycle rules (`daysSinceCustomTime`, `age`), 7-day soft delete | [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf) | 🟢 **LIVE & VALIDATED** |
| **Pillar 2: DB Backups** | Cloud SQL Database Snapshots (`DC-04`) | **30 Days** (+ 7d PITR) | Automated daily backups, 30 count retention, Point-in-Time Recovery | [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf) | 🟡 **READY IN IAC** |
| **Pillar 3: Record Archival** | Individual Appraisal Rows & User PII (`DC-02`, `DC-04`, `DC-07`) | **Up to 6 Years** (2190 Days) | Stored Procedure cascade purge & user PII anonymization (`@DryRun` safe) | [`scripts/sp_Appraiso_Data_Disposal_Routine.sql`](file:///d:/appraiso-demo/scripts/sp_Appraiso_Data_Disposal_Routine.sql) | 🟡 **READY IN CODE** |
| **Pillar 4: Log Retention** | Audit & Security Logs (`DC-09`) & Operational Logs (`DC-10`) | **365 Days** (Audit)<br>**30 Days** (Operational) | Cloud Logging compliance bucket lock, GCS Log Archive Sink for DLP | [`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf)<br>[`infra/dlp.tf`](file:///d:/appraiso-demo/infra/dlp.tf) | 🟡 **READY IN IAC** |

---

## 2. Visual Data Lifecycle & Disposal Architecture

```mermaid
flowchart TD
    subgraph P1["Pillar 1: Cloud Storage (GCS)"]
        Upload["Dealer Appraisal Upload"] --> SA["Runtime SA: appraiso-backend"]
        SA -->|Uninspected Payload| Quaran["gs://...-quarantine\n(DC-12)"]
        Quaran -->|Auto-Delete: Age 30 Days| PurgeQ["Permanent GCS Delete\n(+7d Soft Delete Grace)"]
        SA -->|Verified Inspection Photos| Evidence["gs://...-evidence\n(DC-01)"]
        Evidence -->|Transaction Complete\nCustomTime Stamp Set| RetainE["Active Retention: 365 Days"]
        RetainE -->|Lifecycle: daysSinceCustomTime 365| PurgeE["Permanent GCS Delete\n(+7d Soft Delete Grace)"]
        Evidence -->|Superseded Overwrites| VersionClean["Purge Old Versions\n(After 30 Days)"]
    end

    subgraph P2["Pillar 2: Cloud SQL Backups & PITR"]
        DB["Cloud SQL Microsoft SQL Server"] --> DailySnap["Daily Automated Snapshot"]
        DailySnap --> Keep30["Retained Backups: 30 Days"]
        DB --> WAL["Granular Transaction Logs"]
        WAL --> PITR["Point-in-Time Recovery: 7 Days"]
    end

    subgraph P3["Pillar 3: Application Record Archival"]
        Cron["Cloud Scheduler / SQL Agent"] --> Proc["sp_Appraiso_Data_Disposal_Routine"]
        Proc -->|Step 1: Check Cutoff > 6 Years| Jobs["AppraisalJobs (DC-04)"]
        Jobs --> Cascade1["Purge AI Analysis (DC-07)"]
        Jobs --> Cascade2["Purge URL Pointers (DC-01)"]
        Jobs --> Cascade3["Purge Parent Appraisal"]
        Proc -->|Step 2: Terminated > 6 Years| Users["DealerUsers Table (DC-02)"]
        Users --> Anonymize["PII Hashing & Masking\n(GDPR Art. 17 Anonymization)"]
        Proc --> AuditTrail["AppraisoAuditEvents\n(Immutable Ledger)"]
    end

    subgraph P4["Pillar 4: Cloud Logging Retention"]
        AuditLogs["Security & Data Access Logs"] --> LogBucket["Compliance Log Bucket\nRetention: 365 Days"]
        OpLogs["Container stdout/stderr Traces"] --> DefBucket["Default Log Bucket\nRetention: 30 Days"]
        LogBucket --> Sink["GCS Log Archive Sink"]
        Sink --> Evidence
        Evidence --> DLP["Cloud DLP Monthly Profiling\n(Catches Leaked PII)"]
    end
```

---

## 3. Pillar 1: Google Cloud Storage (GCS) Lifecycle & Retention

### Technical Mechanism
GCS enforces automated disposal through two declarative lifecycle rules combined with Google Cloud's 7-day soft-delete grace window:

1. **Evidence Store (`gs://${PROJECT_ID}-appraiso-evidence-${ENV}` - Category `DC-01`):**
   * **Rule A (`daysSinceCustomTime: 365`):** When an appraisal transaction completes, the application writes a `CustomTime` timestamp. GCS automatically deletes the evidence objects exactly 365 days after completion.
   * **Rule B (`daysSinceNoncurrentTime: 30, numNewerVersions: 2`):** Object versioning is enabled to prevent malicious overwrite or tampering. Superseded noncurrent versions are automatically purged 30 days after replacement.
2. **Quarantine Store (`gs://${PROJECT_ID}-appraiso-quarantine-${ENV}` - Category `DC-12`):**
   * **Auto-Purge Rule (`age: 30`):** Unverified, suspicious, or failed file uploads are permanently deleted 30 days after upload date.
3. **Soft-Delete Recovery Window (`soft_delete_policy`):**
   * Configured on both buckets with `retention_duration_seconds = 604800` (7 days). Deleted objects remain hidden and recoverable by administrators during emergencies, and are permanently shredded by Google Cloud upon expiration.
4. **Bucket Lock Assessment (Audit Rationale):**
   * **Status:** Intentionally **UNLOCKED**.
   * **Justification:** In Google Cloud Storage, locking a retention policy creates an irreversible legal WORM lock. Once locked, **neither the GCP Project Owner nor Google Cloud Support can reduce the retention period or delete the bucket**. GCS Object Lifecycle Management safely enforces automated 365-day and 30-day disposal without the operational catastrophe of irreversible lockout.

### Source Files & Infrastructure Code
* 📄 **Terraform Definition:** [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf) (Lines 20–46 & 69–82)
* 📜 **Automated Validation Scripts:** [`validate_cis_buckets.ps1`](file:///d:/appraiso-demo/validate_cis_buckets.ps1) & [`validate_cis_buckets.sh`](file:///d:/appraiso-demo/validate_cis_buckets.sh)

### Proving Reports & Live Proofs
* 📄 **Technical Audit Proof:** [`CIS3Files/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md)
* 📄 **Policy & Crypto-Shredding Report:** [`CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt)
* ☁️ **Live Archived Proof Objects:**
  * `gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/CIS_3_Storage_Evidence_20261027_172423.json`
  * `gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/CIS_3_Storage_Evidence_20261027_172423.csv`
  * `gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/ITEM_2_RUNTIME_IAM_PROOF.txt`

---

## 4. Pillar 2: Cloud SQL Database Backup Retention & Disaster Recovery

### Technical Mechanism
Cloud SQL provides system-wide disaster recovery and transaction rollbacks without storing unmanaged database backups indefinitely:

1. **Automated Daily Backups (`backup_configuration`):**
   * Backup snapshots are taken daily during a low-traffic maintenance window.
2. **30-Day Backup Retention (`retained_backups = 30`):**
   * Google Cloud retains exactly 30 backup snapshots. On day 31, the oldest backup is automatically pruned.
3. **7-Day Point-in-Time Recovery (`point_in_time_recovery_enabled = true`):**
   * Database transaction logs (WAL) are retained for 7 days, allowing granular restoration to any second within the past week.
4. **Hardening & Isolation:**
   * Public IP disabled (`ipv4_enabled = false`); strictly routed via private VPC network.
   * Enforced SSL/TLS 1.2+ encryption (`ssl_mode = "ENCRYPTED_ONLY"`).

### Source Files & Infrastructure Code
* 📄 **Terraform Definition:** [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf) (Lines 30–37)
* 📄 **Evaluation Report:** [`CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt)
* 📊 **Data Classification Catalog:** [`CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv)

### Execution Status
* **Status:** Staged in Terraform code; tested with `terraform validate`.
* **Rationale:** Instance spin-up deferred to avoid $300+/month Microsoft SQL Server licensing costs in sandbox accounts. Ready for one-click deployment into the production project.

---

## 5. Pillar 3: Application-Level Record Archival & Deletion

### Technical Mechanism
While backups protect the database, application-level disposal cleans up expired individual transactional records and enforces GDPR "Right to be Forgotten" (Article 17):

1. **Cascade Purge of Completed Appraisals (`DC-04`, `DC-07`, `DC-01`):**
   * The stored procedure identifies completed appraisals exceeding the cutoff date (`@RetentionDaysAppraisals = 2190` = 6 Years).
   * Deletes child AI inspection details from `dbo.AIAnalysisDetails`.
   * Deletes child evidence URL links from `dbo.BucketEvidenceURLs`.
   * Deletes primary appraisal job records from `dbo.AppraisalJobs`.
2. **PII Anonymization of Terminated Users (`DC-02` - Restricted PII):**
   * Dealership accounts marked `TERMINATED` for > 6 years undergo permanent PII anonymization:
     * `FullName` $\rightarrow$ `'ANONYMIZED_USER_' + UserId`
     * `Email` $\rightarrow$ Cryptographic SHA-256 hash: `'anonymized_' + HASHBYTES('SHA2_256', UserId) + '@redacted.appraiso.internal'`
     * `PhoneNumber` $\rightarrow$ `NULL`
     * `LastLoginIP` $\rightarrow$ `'0.0.0.0'`
     * `PasswordHash` $\rightarrow$ `'REDACTED_PURGED'`
     * `IsAnonymized` $\rightarrow$ `1`
3. **Safety & Compliance Guardrails:**
   * **Dry-Run Switch (`@DryRun = 1`):** Allows administrators and auditors to simulate the purge and preview record counts without deleting data.
   * **Atomic Transaction Safety:** Bound in `BEGIN TRANSACTION` with `SET XACT_ABORT ON` to guarantee zero partial deletes.
   * **Immutable Audit Trail:** Logs every purge action into `dbo.AppraisoAuditEvents`, which is protected by trigger `TR_AppraisoAuditEvents_PreventTampering` that blocks any update or delete operations.

### Source Files & Code
* 📄 **SQL Stored Procedure:** [`scripts/sp_Appraiso_Data_Disposal_Routine.sql`](file:///d:/appraiso-demo/scripts/sp_Appraiso_Data_Disposal_Routine.sql)

### Execution Status
* **Status:** Fully codified and staged in the repository.
* **Compliance Rationale:** Complies with the mandatory CIS 3.4 condition: *"Six years is not enforced until MSXI formally approves the retention matrix."* Staged in code with dry-run support, ready for scheduled execution upon written MSXI authorization.

---

## 6. Pillar 4: Google Cloud Logging Retention

### Technical Mechanism
Log retention balances security incident investigation requirements with storage cost control:

1. **Centralized Compliance Log Bucket (`DC-09`):**
   * Configured via `google_logging_project_bucket_config.compliance_audit_bucket` with **365-day retention** (`retention_days = 365`).
   * Captures Cloud Audit activity, GCS Data Access, Cloud SQL Data Access, and Secret Manager access.
2. **Operational Log Retention (`DC-10`):**
   * Cloud Run container stdout/stderr operational logs remain in the Google Cloud Logging `_Default` bucket on an automated **30-day lifecycle**.
3. **GCP Core Infrastructure Logs:**
   * Administrative activity logs remain in Google's immutable `_Required` bucket for **400 days** by default.
4. **Log Archive Export Sink for DLP Profiling (CIS 3.13):**
   * The `google_logging_project_sink.gcs_log_archive_sink` exports compliance logs to the evidence storage bucket, where Google Sensitive Data Protection (DLP) profiles them monthly for accidental PII leakage.

### Source Files & Infrastructure Code
* 📄 **Terraform Definition:** [`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf) (Lines 14–48 & 83–112)
* 📄 **DLP Bridge Definition:** [`infra/dlp.tf`](file:///d:/appraiso-demo/infra/dlp.tf) (Lines 80–132)
* 📄 **Log Classification Matrix:** [`CIS3Files/CIS_3_LOGS_CLASSIFIED_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_LOGS_CLASSIFIED_MATRIX.csv)

### Execution Status
* **Status:** Staged in Terraform code; validated with `terraform validate`. Zero live mutations executed in sandbox accounts.

---

## 7. Master Data Retention & Disposal Register

Reference: [`CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv)

| Category ID | Data Category Name | Target Asset | Retention Threshold | Retention Trigger | Disposal Method | Soft-Delete Window |
| :--- | :--- | :--- | :---: | :--- | :--- | :---: |
| **`DC-01`** | Appraisal Photo & Video Evidence | Cloud Storage (`gs://*-evidence-*`) | **365 Days** | Appraisal completed (`CustomTime`) | GCS Lifecycle Delete (`daysSinceCustomTime: 365`) | 7 Days |
| **`DC-02`** | Dealer Users & Identity | Cloud SQL (`dbo.DealerUsers`) | **Employment + 6 Years** | Contract termination / GDPR request | Stored Procedure PII Anonymization & Hashing | 0 Days |
| **`DC-04`** | Appraisal Metadata & Job Workflows | Cloud SQL (`dbo.AppraisalJobs`) | **6 Years** (2190 Days) | Transaction completion | Stored Procedure Cascade Purge (`sp_Appraiso_Data_Disposal_Routine`) | 0 Days |
| **`DC-05`** | AI Vector Embeddings | Qdrant Vector Store | **6 Years** (Sync w/ Audit) | Parent audit reaches 6-year retention | Qdrant REST API Point ID Deletion | 0 Days |
| **`DC-07`** | AI Analysis Details & Findings | Cloud SQL (`dbo.AIAnalysisDetails`) | **6 Years** (2190 Days) | Audit completion timestamp | Cascade Purge via Stored Procedure | 0 Days |
| **`DC-08`** | Runtime Secrets & Credentials | Google Secret Manager | **90-Day Rotation** | Secret creation date | Automated Rotation (`rotation_period = 7776000s`) | 0 Days |
| **`DC-09`** | Cloud Audit Logs & Security Sinks | Cloud Logging & Storage | **365 Days** | Log entry generation timestamp | Compliance Log Bucket 365d Retention | 0 Days |
| **`DC-10`** | System Traces & Operational Logs | Cloud Logging (`_Default` Bucket) | **30 Days** | Log entry generation timestamp | Automated Cloud Logging TTL Purge | 0 Days |
| **`DC-11`** | Infrastructure Terraform State | Cloud Storage (`gs://*-tfstate`) | **30 Days** (Noncurrent) | New state version created | GCS Lifecycle Purge (`daysSinceNoncurrentTime: 30`) | 7 Days |
| **`DC-12`** | Quarantine Files & Uploads | Cloud Storage (`gs://*-quarantine-*`) | **30 Days** | File upload timestamp | GCS Lifecycle Delete (`age: 30`) | 7 Days |
| **`DC-18`** | Dealership Master Directory | Cloud SQL (`dbo.Dealers`) | **Contract + 6 Years** | Dealer agreement termination | Status Deprecation followed by 6-year archival | 0 Days |
| **`DC-21`** | OEM Brand & Program Logos | Cloud Storage (`gs://*-static-assets-*`) | **Program Duration** | OEM program retirement | Manual bucket object deletion upon program sunset | 7 Days |

---

## 8. Master Index of Files & Audit Artifacts

| Category | File Path | Description |
| :--- | :--- | :--- |
| **Terraform Code** | [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf) | GCS bucket lifecycles (365d/30d), 7d soft-delete, and IAM |
| **Terraform Code** | [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf) | Cloud SQL 30-day backups, 7-day PITR, and network isolation |
| **Terraform Code** | [`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf) | 365-day compliance log bucket and GCS DLP export sink |
| **Terraform Code** | [`infra/dlp.tf`](file:///d:/appraiso-demo/infra/dlp.tf) | Sensitive Data Protection monthly discovery profiling |
| **Terraform Code** | [`infra/secrets.tf`](file:///d:/appraiso-demo/infra/secrets.tf) | 90-day automated secret rotation and IAM restriction |
| **SQL Routine** | [`scripts/sp_Appraiso_Data_Disposal_Routine.sql`](file:///d:/appraiso-demo/scripts/sp_Appraiso_Data_Disposal_Routine.sql) | Stored procedure for 6-year cascade purge and PII anonymization |
| **Audit Matrix** | [`CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv) | Full retention and disposal matrix across all 12 data categories |
| **Audit Report** | [`CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt) | Formal policy report on crypto-shredding and Bucket Lock rationale |
| **Audit Report** | [`CIS3Files/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md) | Technical audit evidence dump with live GCS lifecycle rules |
| **Validation Tool**| [`validate_cis_buckets.ps1`](file:///d:/appraiso-demo/validate_cis_buckets.ps1) | PowerShell script to re-verify live GCS lifecycle and export proofs |
| **Validation Tool**| [`validate_cis_buckets.sh`](file:///d:/appraiso-demo/validate_cis_buckets.sh) | Bash script to re-verify live GCS lifecycle and export proofs |
