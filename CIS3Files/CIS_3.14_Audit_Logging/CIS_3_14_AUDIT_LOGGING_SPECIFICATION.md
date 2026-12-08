# CIS Controls v8.1 — Safeguard 3.14: Log Sensitive Data Access Specification
## Centralized Cloud & Application Audit Logging Architecture

---

### Document Control
- **Document ID:** APPRAISO-CIS-3.14-LOG-SPEC-v1.0
- **Safeguard Reference:** CIS Controls v8.1 Safeguard 3.14 (Implementation Group 2 & 3)
- **Classification:** MSXI Confidential / Regulatory Compliance Document
- **Primary Systems:** Google Cloud Logging, Cloud Audit Logs, Google Cloud Storage (GCS), Cloud SQL (Microsoft SQL Server `dbo.AppraisoAuditEvents`), Google Secret Manager, Cloud Armor WAF, Vertex AI (Gemini 1.5)
- **Environments Covered:** `DEV` (`newaiproject-510015`), `NPD` (`smart-audit-engine-npd`), `QA` (`smart-audit-engine-qa`), `PROD` (`smart-audit-engine-prd`)
- **Author:** MSXI / Appraiso DevSecOps & Architecture Engineering Team
- **Effective Date:** November 2026

---

## 1. Executive Summary & Objective

CIS Controls v8.1 Safeguard 3.14 establishes:
> *"Log sensitive data access, including as a minimum, modification and disposal. Capture actor, target asset, action, timestamp, result, and correlation ID."*

While preventative security controls (encryption, network segmentation, and DLP) protect sensitive data from unauthorized exfiltration, **audit logging provides the non-repudiable forensic ledger** that proves *who* accessed *what* sensitive asset, *when*, and *for what business purpose*.

The Appraiso platform implements a **Two-Tier Audit Logging Framework**:
1. **Infrastructure-Level Cloud Audit Logs:** Enforced across Google Cloud managed services via Infrastructure-as-Code in `infra/logging.tf` and `infra/sql.tf`, capturing all administrative and data access operations on Cloud Storage, Secret Manager, and Cloud SQL.
2. **Business-Level Application Audit Ledger:** Enforced inside Microsoft SQL Server via `dbo.AppraisoAuditEvents` in `scripts/sp_Appraiso_Data_Disposal_Routine.sql`, capturing end-user PII reads, V4 pre-signed URL creation, AI valuation vs. human override, and data purge events.

---

## 2. Infrastructure-Level Cloud Audit Logging (Layer 1)

Infrastructure audit logging captures all API interactions with sensitive Google Cloud services, independent of application code.

### 2.1 Services with Enabled Cloud Audit Data Access Logs

Declared in `infra/logging.tf` and `infra/sql.tf` via `google_project_iam_audit_config`:

| Service API | Enabled Log Types | Monitored Actions |
| :--- | :--- | :--- |
| **`storage.googleapis.com`** | `DATA_READ`<br>`DATA_WRITE`<br>`ADMIN_READ` | Object downloads (`storage.objects.get`), direct signed uploads (`storage.objects.create`), bucket ACL updates, lifecycle policy changes. |
| **`secretmanager.googleapis.com`** | `DATA_READ`<br>`DATA_WRITE`<br>`ADMIN_READ` | Secret version retrievals (`secrets.versions.access`), secret rotations, secret payload creations, IAM policy modifications. |
| **`sqladmin.googleapis.com`** | `DATA_READ`<br>`DATA_WRITE`<br>`ADMIN_READ` | Database configuration updates, user credential changes, backup exports, failover events, network peering changes. |

### 2.2 Centralized Compliance Bucket & Aggregated Log Sink
- **Compliance Log Bucket (`google_logging_project_bucket_config.compliance_audit_bucket`):**
  - Identifier: `appraiso-audit-logs-${var.environment}`
  - Location: `global`
  - Retention: **365 Days (1 Full Year)**
  - Immutability: Governed by `locked = var.lock_audit_log_retention` (irreversible bucket lock preventing premature deletion or truncation).
- **Aggregated Security Sink (`google_logging_project_sink.compliance_audit_sink`):**
  - Aggregates Cloud Audit Activity, Data Access, GCS bucket events, Cloud SQL events, Secret Manager access, and Cloud Armor WAF security blocks into the central compliance bucket.
- **Long-Term GCS Compliance Log Archive Sink (`google_logging_project_sink.gcs_log_archive_sink`):**
  - Exports nightly audit log archives to `gs://${var.project_id}-appraiso-evidence-${var.environment}` to ensure security logs are automatically profiled by monthly Cloud DLP discovery jobs.

---

## 3. Application-Level Immutable Audit Ledger (Layer 2)

Cloud Audit Logs capture infrastructure API calls, but enterprise compliance (SOC 2, ISO 27001, GDPR) requires capturing **application-level business events**.

### 3.1 Relational Schema (`dbo.AppraisoAuditEvents`)
Codified in `scripts/sp_Appraiso_Data_Disposal_Routine.sql`, the central audit table schema enforces the 6 mandatory CIS 3.14 attributes:

```sql
CREATE TABLE [dbo].[AppraisoAuditEvents] (
    [AuditEventId]        BIGINT IDENTITY(1,1) NOT NULL,
    [EventTimestamp]      DATETIMEOFFSET(7) NOT NULL DEFAULT (SYSDATETIMEOFFSET()),
    [UserId]              NVARCHAR(100) NOT NULL,       -- Actor / Identity
    [UserRole]            NVARCHAR(50) NOT NULL,        -- Role (e.g. DEALER_APPRAISER, AUDIT_LEAD)
    [DealerId]            NVARCHAR(50) NULL,            -- Multi-tenant Dealership ID
    [EventType]           NVARCHAR(50) NOT NULL,        -- Action Enum
    [ResourceTarget]      NVARCHAR(100) NOT NULL,       -- Target (e.g. 'dbo.AppraisalJobs', 'gs://appraiso-evidence')
    [ResourceId]          NVARCHAR(100) NOT NULL,       -- Primary Key (AppraisalId, VIN, UserId)
    [ClientIpAddress]     NVARCHAR(45) NOT NULL,        -- Source IPv4 / IPv6
    [EventDetailsSummary] NVARCHAR(1000) NOT NULL,      -- Sanitized Context (ZERO plaintext secrets)
    [IsImmutable]         BIT NOT NULL DEFAULT (1),
    CONSTRAINT [PK_AppraisoAuditEvents] PRIMARY KEY CLUSTERED ([AuditEventId] ASC)
);
```

### 3.2 Standardized Application Event Types (`EventType` Enum)

| EventType Enum | Triggering Application Action | Captured Audit Context |
| :--- | :--- | :--- |
| **`SENSITIVE_READ`** | User views customer PII or appraisal contact information. | User ID, viewed record ID, client IP. |
| **`SENSITIVE_CHANGE`** | User modifies inspection item scores, defect annotations, or profile data. | User ID, field updated, old vs new hash. |
| **`SENSITIVE_DELETE`** | Automated retention cron or DBA purges expired appraisal records. | Disposal agent ID, count of purged records. |
| **`SIGNED_URL_ISSUED`** | Backend generates a 15-minute V4 signed upload/download URL for mobile photo capture. | Uploader identity, targeted object path in GCS, TTL. |
| **`AI_SUGGESTION_GENERATED`** | Vertex AI (Gemini 1.5) analyzes vehicle photo and generates damage estimate. | Gemini model version, suggested defect rating, confidence. |
| **`HUMAN_OVERRIDE`** | Human appraiser rejects or adjusts an AI-generated damage score. | Appraiser ID, reason code, adjusted labor hours/score. |
| **`REPORT_GENERATED`** | Formal PDF appraisal certificate exported or emailed to dealer. | Recipient email domain, appraisal ID, certificate SHA-256. |

### 3.3 Immutability & Anti-Tampering Enforcement
To guarantee audit ledger integrity, `dbo.AppraisoAuditEvents` is protected by a SQL Server `INSTEAD OF` trigger:

```sql
CREATE TRIGGER [dbo].[TR_AppraisoAuditEvents_PreventTampering]
ON [dbo].[AppraisoAuditEvents]
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    RAISERROR ('Security Violation: AppraisoAuditEvents is an immutable audit log. Records cannot be updated or deleted.', 16, 1);
    ROLLBACK TRANSACTION;
END;
```

**Security Result:**
- The application service account has `INSERT` and `SELECT` permissions only.
- Any rogue actor or compromised service attempting an `UPDATE` or `DELETE` query receives **fatal Error 50001**, and the transaction is instantly rolled back.

---

## 4. The Golden Rule of CIS 3.14: "Do NOT Log Secrets or Evidence Payloads"

CIS Safeguard 3.14 mandates:
> *"Do not log secrets or full evidence content."*

Appraiso enforces strict boundaries to prevent credential leakage into audit trails:
1. **Secret Manager Auditing:**
   - GCP Cloud Audit Logs record *that* `secretmanager.versions.access` was requested by `appraiso-backend-dev`, the caller IP, and timestamp.
   - The decrypted secret payload (database password, JWT secret, API key) is **never passed to the logging daemon**.
2. **Application Log Interceptors:**
   - Winston/Morgan logging middleware sanitizes authorization headers (`Bearer ***REDACTED***`), password parameters, and card numbers before writing traces.
3. **Audit Ledger Summaries:**
   - The `[EventDetailsSummary]` column in `dbo.AppraisoAuditEvents` records high-level operational descriptions (e.g. `"Completed appraisal for VIN 1HGCR2F83HA... finalized with score 94"`), never raw biometric, password, or binary image bytes.

---

## 5. Retention Schedule & Stream Segregation

All Appraiso log streams are cataloged in `CIS_3_LOGS_CLASSIFIED_MATRIX.csv` across three retention tiers:

| Stream Tier | Data Category | Destination | Retention Period | Disposal Method |
| :--- | :---: | :--- | :---: | :--- |
| **Security & Data Access Logs** | `DC-09` | `appraiso-audit-logs-${var.environment}` | **365 Days** | Google Cloud Bucket Lock TTL expiration. |
| **Application Audit Ledger** | `DC-11` | `dbo.AppraisoAuditEvents` | **6 Years (2,190 Days)** | Statutory appraisal retention lifecycle via `sp_Appraiso_Data_Disposal_Routine`. |
| **Operational stdout/stderr Traces** | `DC-10` | `_Default` Cloud Logging Bucket | **30 Days** | Standard automated Cloud Logging lifecycle expiration. |

---

## 6. Verification & Auditor Proof Procedure

Compliance with CIS Controls v8.1 Safeguard 3.14 is continuously verified via automated tooling:
1. **Automated Verification:**
   ```bash
   python scripts/verify_cis_3_14_audit_logging.py
   ```
2. **Cloud Discovery Engine:**
   ```bash
   python scripts/fetch_cis_3_14_audit_logging.py --project-id smart-audit-engine-npd
   ```
3. **Auditor Proof Files:**
   - Markdown: `CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_PROOF.md`
   - JSON: `CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_PROOF.json`
   - Master Catalog: `CIS3Files/CIS_3.14_Audit_Logging/CIS_3_LOGS_CLASSIFIED_MATRIX.csv`

---
*MSXI Appraiso DevSecOps — Ensuring Uncompromising Audit Logging and CIS Controls v8.1 Compliance.*
