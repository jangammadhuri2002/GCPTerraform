# Appraiso CIS Controls v8.1 — Sensitive Data Protection (DLP) Evaluation: Secrets & Logging Architecture
**Document Reference:** `APPRAISO-CIS-DLP-EVAL-001`  
**Applicable Controls:** CIS 3.2, CIS 3.7, CIS 3.11, CIS 3.13, CIS 3.14, CIS 8.2, CIS 8.3  
**Target Environments:** NPD (`smart-audit-engine-npd`), QA (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`)  
**Data Classifications Covered:** `DC-08` (Secrets - Restricted), `DC-09` (Audit Logs - Confidential), `DC-10` (Operational Logs - Internal)  

---

## 1. Executive Summary for MSXI Compliance Auditors

CIS Safeguard 3.13 requires organizations to:
> *"After classification approval, evaluate Sensitive Data Protection for applicable GCS/Cloud SQL data classes and configure discovery/profiling and alert/remediation workflow. Avoid sending unsupported media unnecessarily; **scope DLP to data types where it produces useful findings**."*

This document formalizes Appraiso's technical evaluation of Google Cloud Sensitive Data Protection (Cloud DLP / SDP) across **Secret Manager (DC-08)** and **Cloud Logging (DC-09/DC-10)**.

### Evaluation Verdict

| Asset Class | DLP Profiling Feasible? | Formal Architectural Determination | Primary Compliance Enforcement Mechanism |
| :--- | :---: | :---: | :--- |
| **GCS Evidence Buckets (`DC-01`, `DC-12`)** | **YES** | **DEPLOYED & RUNNING** | Monthly automated DLP profiling across 8 infoTypes in `us-central1`. |
| **Cloud SQL Database (`DC-04`)** | **YES** | **EVALUATED & CODIFIED** | Data classification matrix mapped; profiling ready upon PROD instance spin-up. |
| **Secret Manager (`DC-08`)** | ❌ **NO** | **EXCLUDED (By Security Design)** | **Anti-pattern & security hazard.** Enforced via KMS AES-256 encryption, 90-day rotation, and least-privilege IAM. |
| **Cloud Logging (`DC-09`, `DC-10`)** | ⚠️ **PARTIAL** | **TWO-TIER DEFENSE IMPLEMENTED** | **Tier 1:** Proactive in-app container log masking (Prevention).<br>**Tier 2:** Asynchronous DLP profiling on exported GCS log archives (Detection). |

---

## 2. Why Running DLP on Secret Manager (`DC-08`) Is Meaningless & Counter-Productive

When evaluating whether to run DLP inspection on Google Secret Manager, Appraiso InfoSec and Cloud Engineering arrived at an unambiguous conclusion: **Running DLP on Secret Manager is technically unsupported, operationally meaningless, and introduces severe security vulnerabilities.**

```
+----------------------------------------------------------------------------------------------------+
|                               THE SECRET MANAGER DLP PARADOX                                       |
|                                                                                                    |
|  [Secret Vault]               [DLP Inspection Engine]                  [DLP Inspection Logs]       |
|  +--------------------+       +-----------------------+                +-------------------------+ |
|  | DB Password        | ----> | Decrypts Key in Memory| -------------> | "Found: 24-char Secret" | |
|  | Private RSA Key    |       | Scans Regex / Entropy |                | (RISK: Raw credentials | |
|  | API Access Token   |       +-----------------------+                |  cached in scan report) | |
|  +--------------------+                                                +-------------------------+ |
|            ^                                                                        |              |
|            |========================================================================+              |
|                             VIOLATES CIS 3.14: "DO NOT LOG SECRETS"                                |
+----------------------------------------------------------------------------------------------------+
```

### The 4 Technical Reasons for Exclusion:

### 1. Inherent Platform Limitation (Google Cloud Design)
Google Cloud Sensitive Data Protection is engineered to discover PII inside **data storage engines** (Cloud Storage buckets, BigQuery tables, Cloud SQL databases, and Datastore). Google does **not** provide a Secret Manager target for Cloud DLP profiling. Secret Manager is a cryptographic key vault, not a document repository.

### 2. High-Entropy False Positives & Meaningless Output
Secrets are high-entropy cryptographic strings (e.g. 256-bit AES keys, SHA-512 hashes, RSA private keys, and random alphanumeric tokens). A DLP engine looking for social security numbers, credit cards, or names will either:
- Generate 100% false positive noise (flagging random cryptographic hashes as dummy numbers), or
- Generate 0 useful findings, adding zero security value.

### 3. The "Decryption Risk" (DLP Exposes What It Tries to Protect)
To inspect a secret with DLP, the inspection engine must be granted `roles/secretmanager.secretAccessor` to decrypt the secret payload in cleartext. When the DLP engine flags a finding, it records the snippet in a BigQuery findings table or Cloud Logging entry. This creates an unencrypted cleartext trail of your private database credentials and API keys in inspection logs.

### 4. Direct Violation of CIS Safeguard 3.14
CIS Control 3.14 strictly dictates:
> *"Enable required Cloud Audit Data Access logs... **Do not log secrets or full evidence content**."*

Decrypting secrets to pass them through an inspection scanner directly contradicts this mandatory safeguard.

### The Correct CIS Compensating Controls for Secrets (`DC-08`):
Rather than scanning secrets, CIS Controls require securing their access, rotation, and lifecycle:
- **CIS 3.3 (Least Privilege Access):** Secrets are restricted exclusively to runtime service accounts via `roles/secretmanager.secretAccessor`. Zero project-wide or public access.
- **CIS 3.7 (Classification):** Every secret is tagged with `category_id = "dc-08"` and `classification_tier = "restricted"`.
- **CIS 3.11 (Encryption at Rest):** All secrets are cryptographically sealed using Google-Managed Encryption Keys (AES-256) or Customer-Managed Cloud KMS keys.
- **CIS 1.11 / CIS 3.4 (Automated Rotation):** Secrets enforce a mandatory **90-day rotation schedule** (`rotation_period = "7776000s"`).
- **CIS 3.14 (Access Auditing):** Cloud Audit Data Access logs capture every retrieval attempt without recording the secret payload.

---

## 3. Appraiso's Two-Tier Architecture for Cloud Logging (`DC-09`, `DC-10`)

For Cloud Logging, running continuous real-time DLP inspection on streaming container logs (stdout/stderr) introduces **high latency**, **runaway network cost**, and **architectural fragility**. 

More fundamentally, detecting PII *after* it has already entered Cloud Logging is a reactive failure. To solve this, Appraiso implements a **Two-Tier Defense Architecture**:

```
+----------------------------------------------------------------------------------------------------+
|                     APPRAISO TWO-TIER LOGGING DATA PROTECTION ARCHITECTURE                         |
|                                                                                                    |
|  TIER 1: PROACTIVE IN-APP SANITIZATION (Prevention at Source)                                      |
|  +-----------------------------------------------------------------------------------------------+ |
|  | [Cloud Run Backend API (Node.js)]                                                             | |
|  |   - Winston / Morgan JSON Logger with custom regex sanitization middleware                    | |
|  |   - Automatically redacts: passwords, bearer tokens, SSNs, credit cards, full VINs            | |
|  |   - Writes ONLY sanitized, structured operational logs to stdout                              | |
|  +-----------------------------------------------+-----------------------------------------------+ |
|                                                  |                                                 |
|                                                  v                                                 |
|  TIER 2: ASYNCHRONOUS GCS ARCHIVE PROFILING (Detection at Rest)                                    |
|  +-----------------------------------------------+-----------------------------------------------+ |
|  | [Google Cloud Logging Compliance Sink]                                                        | |
|  |   - Batches and exports compliance audit logs nightly to GCS:                                 | |
|  |     gs://${PROJECT_ID}-appraiso-evidence-${ENV}/log-archive/YYYY/MM/DD/*.json                  | |
|  |                                               |                                                 | |
|  |                                               v                                                 | |
|  | [Sensitive Data Protection (Cloud DLP) Discovery Job: appraiso-gcs-profiling]                  | |
|  |   - Already deployed and active in us-central1 (infra/dlp.tf)                                  | |
|  |   - Automatically scans log-archive/ objects for the 8 standard infoTypes                     | |
|  |   - Emits alerts to Security Command Center (SCC) if accidental PII leakage is detected        | |
|  +-----------------------------------------------------------------------------------------------+ |
+----------------------------------------------------------------------------------------------------+
```

### Tier 1: Proactive In-App Redaction (Prevention at the Source)
- **Mechanism:** In the Cloud Run backend application code, logging middleware intercepts all outgoing log payloads.
- **Enforcement:** Sensitive request headers (`Authorization`, `Cookie`), authentication payloads, and raw appraisal PII are masked (`***REDACTED***`) before write operations.
- **Compliance Benefit:** Prevents PII from ever reaching Google Cloud Logging, satisfying GDPR Article 25 (Data Protection by Design).

### Tier 2: Asynchronous GCS Archive Profiling (Continuous Detection)
- **Mechanism:** A Cloud Logging sink exports compliance and audit logs to the long-term evidence bucket:
  `gs://${PROJECT_ID}-appraiso-evidence-${ENV}/log-archive/`
- **Enforcement:** Because the logs land as objects inside Google Cloud Storage, they **fall directly within the scope of our live GCS Sensitive Data Protection profiling configuration (`appraiso-gcs-profiling`)**.
- **Coverage:** Scans monthly for 8 specific PII and automotive infoTypes:
  1. `EMAIL_ADDRESS`
  2. `PERSON_NAME`
  3. `PHONE_NUMBER`
  4. `STREET_ADDRESS`
  5. `US_DRIVERS_LICENSE_NUMBER`
  6. `US_SOCIAL_SECURITY_NUMBER`
  7. `CREDIT_CARD_NUMBER`
  8. `VEHICLE_IDENTIFICATION_NUMBER` (VIN)
- **Compliance Benefit:** Delivers automated, reproducible PII discovery without impacting live API performance or creating runaway billing.

---

## 4. How This Is Implemented in Terraform

To codify Tier 2 into your infrastructure, two clean Terraform resources are defined:

### 1. Cloud Logging Export Sink ([`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf))
Routes audit logs to the long-term GCS archive:
```hcl
resource "google_logging_project_sink" "gcs_log_archive_sink" {
  name        = "appraiso-gcs-log-archive-sink-${var.environment}"
  project     = var.project_id
  destination = "storage.googleapis.com/${google_storage_bucket.evidence_bucket.name}/log-archive"

  filter = <<EOT
LOG_ID("cloudaudit.googleapis.com/activity") OR
LOG_ID("cloudaudit.googleapis.com/data_access") OR
resource.type="cloud_run_revision"
EOT

  unique_writer_identity = true
}

# Grant the Sink Service Account permission to write log objects into the bucket
resource "google_storage_bucket_iam_member" "log_sink_gcs_writer" {
  bucket = google_storage_bucket.evidence_bucket.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.gcs_log_archive_sink.writer_identity
}
```

### 2. DLP Discovery Profiling Inclusion ([`infra/dlp.tf`](file:///d:/appraiso-demo/infra/dlp.tf))
Ensures the existing monthly GCS discovery configuration profiles the `log-archive/` directory alongside appraisal evidence:
```hcl
targets {
  cloud_storage_target {
    filter {
      collection {
        include_regexes {
          patterns {
            cloud_storage_regex {
              project_id_regex  = var.project_id
              bucket_name_regex = google_storage_bucket.evidence_bucket.name
            }
          }
        }
      }
    }
  }
}
```

---

## 5. How to Test and Prove This in Another Project (`smart-audit-engine-npd`)

To prove to an auditor that this pipeline actively catches PII in logs, execute this 3-step test:

### Step 1: Emit a Controlled Synthetic Test Log
Emit a synthetic log entry containing dummy test PII via `gcloud`:
```bash
gcloud logging write appraiso-test-log \
  '{"event": "audit_simulation", "user": "test-auditor@example.com", "vin": "1HGCR2F83HA000000"}' \
  --severity=INFO \
  --project=smart-audit-engine-npd
```

### Step 2: Verify the Sink Archives the Log to GCS
Verify that the log sink captures the event and writes it to the GCS archive:
```bash
gcloud storage ls gs://smart-audit-engine-npd-appraiso-evidence-dev/log-archive/
```

### Step 3: Run / Inspect DLP Discovery Findings
Query the Sensitive Data Protection findings or trigger an ad-hoc inspection:
```bash
gcloud dlp jobs list --project=smart-audit-engine-npd --location=us-central1
```
**Expected Auditor Result:** DLP inspects the archive object, flags `EMAIL_ADDRESS` and `VEHICLE_IDENTIFICATION_NUMBER` with `LIKELY` confidence, and logs a finding record proving automated detection is operating.

---

## 6. Audit Sign-Off Statement

> *"Appraiso enforces Sensitive Data Protection (CIS 3.13) with surgical precision: Secret Manager is safeguarded through KMS encryption, 90-day rotation, and least-privilege IAM to prevent credential leakage. Cloud Logging enforces data protection through container-level redaction at runtime and continuous automated DLP profiling over exported storage archives."*
