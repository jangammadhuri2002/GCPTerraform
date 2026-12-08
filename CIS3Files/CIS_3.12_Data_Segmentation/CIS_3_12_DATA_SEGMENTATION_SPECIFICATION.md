# CIS Controls v8.1 — Safeguard 3.12: Data Segmentation Specification
## Segment Data Processing and Storage Based on Sensitivity

---

### Document Control
- **Document ID:** APPRAISO-CIS-3.12-SEG-SPEC-v1.0
- **Safeguard Reference:** CIS Controls v8.1 Safeguard 3.12 (Implementation Group 2 & 3)
- **Classification:** MSXI Confidential / Regulatory Compliance Document
- **Primary Systems:** Google Cloud Storage (GCS), Cloud SQL (Microsoft SQL Server), Google Secret Manager, Qdrant Vector Database, Cloud Run Ephemeral Microservices, Google Cloud Logging, Vertex AI (Gemini 1.5)
- **Environments Covered:** `DEV` (`newaiproject-510015`), `NPD` (`smart-audit-engine-npd`), `QA` (`smart-audit-engine-qa`), `PROD` (`smart-audit-engine-prd`)
- **Author:** MSXI / Appraiso DevSecOps & Architecture Engineering Team
- **Effective Date:** October 2026

---

## 1. Executive Summary & Objective

CIS Controls v8.1 Safeguard 3.12 establishes:
> *"Segment data processing and storage based on the sensitivity of the data. Do not process sensitive data on enterprise assets intended for lower-sensitivity data."*

The primary threat vector mitigated by Safeguard 3.12 is **data spillage, lateral privilege escalation, and unintended cross-boundary data leakage**. In modern cloud architectures, simply having "encryption enabled" is insufficient if all data co-mingles in a single database schema, a single shared storage bucket, a wildcard IAM role, or a single container namespace.

The Appraiso platform enforces a **Defense-in-Depth, Multi-Layered Segmentation Framework** spanning:
1. **Physical Storage Segmentation:** Segregated cloud storage buckets and private database instances separated by network and storage classes.
2. **Logical Schema & Tier Segmentation:** Granular database table tiers isolating Customer/Dealer PII from transactional appraisal media, system configurations, and immutable audit logs.
3. **Compute & Runtime Process Segmentation:** Ephemeral, sandboxed Cloud Run microservices processing untrusted media in isolated memory buffers without local disk caching.
4. **Network Perimeter Segmentation:** Private VPC peering, Serverless VPC Access connectors, Private Google Access (PGA), and zero public IP exposure for databases.
5. **Least-Privilege Identity & Credential Segmentation:** Per-secret IAM permissions in Google Secret Manager, eliminating wildcard or project-wide access.
6. **AI/ML Boundary Segmentation:** Mathematical vector embedding isolation in Qdrant (zero customer PII) and enterprise tenant boundaries for Vertex AI.

---

## 2. Multi-Tier Data Classification Taxonomy

Appraiso categorizes all data assets into four strict sensitivity tiers, mapped to Appraiso Data Category IDs (`DC-01` through `DC-12`):

| Classification Tier | Sensitivity Level | Appraiso Data Categories | Permitted Storage Assets | Permitted Compute Engines | Ingress / Egress Boundary |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Tier 1: Restricted** | **Highest** | `DC-08` (Secrets, API Keys, Tokens)<br>`DC-11` (Security Audit Events)<br>`DC-12` (Untrusted Raw Ingress Uploads) | Google Secret Manager (`appraiso-secrets`)<br>Immutable SQL Table (`AppraisoAuditEvents`)<br>Quarantine GCS Bucket (`appraiso-quarantine`) | Cloud Run backend (ephemeral memory only)<br>Dedicated DB Trigger engine<br>Cloud DLP Service Agent | Isolated VPC, strictly internal; Dealer signed upload memory streams with 15-min TTL. |
| **Tier 2: Confidential** | **High** | `DC-01` (Appraisal Photos & Evidence)<br>`DC-02` (Dealer/User Contact PII)<br>`DC-04` (Appraisal Records & Audits) | Evidence GCS Bucket (`appraiso-evidence`)<br>Cloud SQL Microsoft SQL Server (`Users`, `Dealerships`, `Audits`) | Cloud Run backend microservices<br>Private VPC SQL Engine | Private IP via Serverless VPC Access connector; TLS 1.3 enforced; Zero public IP. |
| **Tier 3: Internal** | **Medium** | `DC-03` (Dealership Public Profile)<br>`DC-05` (Qdrant Vector Embeddings)<br>`DC-09` (Audit Compliance Rules)<br>`DC-10` (Appraisal Aggregation Reports) | Cloud SQL (`Rules`, `Reports`, `DealerPrograms`)<br>Qdrant Vector DB Cluster (`appraiso_damage_vectors`) | Cloud Run backend microservices<br>Vertex AI inference pipeline | Private VPC Peering; internal service mesh; no raw customer identity attributes. |
| **Tier 4: Public** | **Low** | `DC-06` (Static Portal Assets)<br>`DC-07` (Terms of Service, Documentation) | Firebase Hosting CDN / GCS Public Web Assets | Cloudflare / Google Cloud CDN Edge Cache | Public HTTPS / TLS 1.3 edge; No sensitive data permitted. |

---

## 3. Resource-by-Resource Segmentation Architecture

### 3.1 Google Cloud Storage (GCS)
Google Cloud Storage implements **Physical Bucket Isolation** governed by Infrastructure as Code in `infra/storage.tf`:

1. **Untrusted Ingress Quarantine Bucket (`${var.project_id}-appraiso-quarantine-${var.environment}`):**
   - **Data Category:** `DC-12` (Restricted / Untrusted).
   - **Isolation Function:** Raw inspection photos uploaded directly from dealer mobile devices land here first via 15-minute V4 Pre-Signed URLs.
   - **Boundary Enforcement:** Objects in this bucket are never rendered to dealer users or auditors. They are isolated until an asynchronous backend verification worker validates MIME type, EXIF sanity, and virus/malware signatures.
   - **Lifecycle Rule:** Automated purge after **30 days** (`age = 30`).
   - **Access Control:** Dealers have write-only pre-signed access; backend service account has `roles/storage.objectCreator`. Zero public access (`public_access_prevention = "enforced"`).

2. **Verified Appraisal Evidence Store (`${var.project_id}-appraiso-evidence-${var.environment}`):**
   - **Data Category:** `DC-01` / `DC-33` (Confidential / Audit Evidence).
   - **Isolation Function:** Holds certified, tamper-evident appraisal photos and inspection videos utilized in vehicle valuation.
   - **Boundary Enforcement:** Files can only be written by the certified backend worker after quarantine promotion.
   - **Lifecycle Rule:** 365-day retention post-transaction completion (`daysSinceCustomTime = 365`) and 30-day noncurrent version cleanup (`numNewerVersions = 2, daysSinceNoncurrentTime = 30`).
   - **Access Control:** `roles/storage.objectViewer` and `roles/storage.objectCreator` granted strictly to `appraiso-backend-${var.environment}` service account. Public access permanently blocked.

3. **Security Audit Log Sink Bucket (Cold Storage):**
   - **Data Category:** `DC-11` (Restricted Audit Logs).
   - **Isolation Function:** Receives GCP Storage and SQL Data Access audit logs exported via Cloud Logging sink. Kept physically distinct from application object storage.

---

### 3.2 Cloud SQL for Microsoft SQL Server
Cloud SQL implements **Dual-Layer Network & Logical Schema Segmentation** defined in `infra/sql.tf` and `scripts/sp_Appraiso_Data_Disposal_Routine.sql`:

1. **Network Layer Segmentation:**
   - **Zero Public IP:** `ipv4_enabled = false` ensures the instance cannot be addressed from the public Internet.
   - **Private VPC Peering:** Bound to `private_network = var.vpc_network_id` (IP range `10.x.x.x`).
   - **Mandatory Transport Encryption:** `ssl_mode = "ENCRYPTED_ONLY"` rejects unencrypted plaintext TDS traffic at the database gateway.
   - **Serverless VPC Access:** Cloud Run backend microservices communicate through a dedicated VPC Connector subnet, ensuring database traffic never leaves Google's private software-defined network.

2. **Logical Schema & Sensitivity Segmentation:**
   All 13 relational tables are logically segregated across four sensitivity tiers:

   - **Tier 1 (Confidential Customer & User PII):**
     - `Users`: Stores user IDs, full names, corporate emails, phone numbers, role definitions, and hashed passwords.
     - `Dealerships`: Stores dealer business identity, dealer code, physical address, and billing contact details.
     - *Handling:* Restricted to authenticated user management endpoints; PII fields are masked in logs and excluded from vector processing.
   - **Tier 2 (Confidential Appraisal Business Records):**
     - `Audits`, `AuditSections`, `AuditItems`, `Evidence`, `AuditComments`, `AuditHistory`, `DealerPrograms`.
     - *Handling:* Contains vehicle VIN, mileage, inspection notes, defect classifications, and valuation scores. Accessible only to authorized appraisers and dealership managers.
   - **Tier 3 (Internal Configuration & Reference Rules):**
     - `SystemSettings`, `Rules`, `Reports`.
     - *Handling:* System operational thresholds, inspection criteria, and generated summary reports. Contains zero PII.
   - **Tier 4 (Restricted Compliance Audit Events):**
     - `dbo.AppraisoAuditEvents`: Stores immutable audit records of all user logins, data access, record modifications, AI suggestion acceptances, and data disposals.
     - *Handling:* Governed by SQL Server trigger `trg_AppraisoAuditEvents_Immutability`. The application service user has `INSERT` privileges only; `UPDATE` and `DELETE` queries are rolled back and raise a fatal security violation error.

3. **Database User & Privilege Segmentation:**
   - `appraiso_app_user`: Least-privilege application account. Has `SELECT`, `INSERT`, `UPDATE` on transactional tables. Zero DDL privileges (`DROP TABLE`, `ALTER TABLE` denied).
   - `appraiso_audit_user`: Read-only compliance auditor account with `SELECT` access to `AppraisoAuditEvents` and `Reports`.
   - `sqlserver_admin`: Master administrative identity used only during migration/bootstrap via Cloud IAP bastion.

---

### 3.3 Google Secret Manager
Secret Manager implements **Granular Per-Secret Segmentation** governed by `infra/secrets.tf`:

1. **Resource Segmentation (10 Discrete Secrets):**
   Rather than storing all credentials in a single environment blob, credentials are split into separate secret objects:
   - `appraiso-db-credentials`: Cloud SQL master and runtime credentials.
   - `qdrant-api-key`: API authentication token for Qdrant vector database.
   - `mailgun-api-key`: API key for transactional email dispatch.
   - `entra-id-client-secret`: Microsoft Azure Entra ID SSO client secret.
   - `firebase-admin-sa-key`: Admin private key for Identity Platform.
   - `gcs-signed-url-key`: Cryptographic key for generating V4 signed URLs.
   - `recaptcha-enterprise-key`: WAF bot mitigation secret.
   - `dlp-crypto-surrogate-key`: Sensitive Data Protection tokenization surrogate key.
   - `pubsub-oidc-secret`: OIDC token verification secret for push subscriptions.
   - `appraiso-jwt-session-secret`: HMAC/RSA key for signing user session JWTs.

2. **Consumer-Scoped IAM Isolation:**
   - Each secret has an explicit `google_secret_manager_secret_iam_member` resource binding `roles/secretmanager.secretAccessor` to its specific consuming service account.
   - **Example:** `dlp-crypto-surrogate-key` is accessible **only** to `service-[PROJECT_NUM]@dlp-api.iam.gserviceaccount.com`. The application backend service account has **zero access** to this key.
   - Project-wide `roles/secretmanager.admin` or `roles/secretmanager.secretViewer` bindings are strictly prohibited.

---

### 3.4 Qdrant Vector Database
The Qdrant Vector Database cluster implements **Mathematical Feature Segregation**:

1. **Payload Isolation:**
   - Collections (`appraiso_vehicle_damage_embeddings`) index 768-dimensional float vectors extracted from inspection photos using vision models.
   - Vector payloads store *only* non-sensitive vehicle defect tags (e.g., `{"component": "front_bumper", "defect_type": "scratch", "severity": 0.85}`).
2. **Complete Customer PII Exclusion:**
   - Customer names, phone numbers, emails, physical addresses, and full VINs are **strictly excluded** from Qdrant vector storage.
   - Qdrant entries reference Cloud SQL solely via an opaque UUID (`audit_item_id`).
3. **Breach Impact Mitigation:**
   - In the event of an unauthorized compromise of the vector database, an attacker acquires only high-dimensional mathematical numbers and defect labels, with zero identifiable customer or dealership information.

---

### 3.5 Cloud Run Ephemeral Microservices
Cloud Run microservices implement **Compute & Process Isolation**:

1. **Container Sandboxing (gVisor):**
   - Cloud Run executes container instances within Google's `gVisor` application kernel sandbox, isolating user-space system calls from the host Linux kernel.
2. **Ephemeral Memory Processing:**
   - Untrusted inspection images received from dealers are processed in volatile memory buffers (`/dev/shm` or RAM streams).
   - Images are analyzed, validated, and transferred to GCS evidence storage without writing persistent state to local container disk volumes.
3. **Non-Root Execution:**
   - Containers run under an unprivileged UID (`nobody` or `appraiso:10001`).
   - Read-only root filesystem (`read_only_root_filesystem = true`) prevents malicious binary drops or payload persistence.

---

### 3.6 Google Cloud Logging & Audit Trails
Cloud Logging enforces **Log Stream Segregation**:

1. **Operational vs. Audit Streams:**
   - Standard application output (`stdout` / `stderr`) routes to the `_Default` log bucket with standard 30-day retention.
   - Security Audit logs (Google Cloud Storage Data Access, Cloud SQL Data Access, IAM modifications) route to an immutable `appraiso-security-audit-sink`.
2. **PII Masking at Ingress:**
   - Application logging middleware utilizes regex interceptors to sanitize authorization headers, session cookies, driver license numbers, and payment details before emitting log lines.

---

### 3.7 Vertex AI / Gemini 1.5 Pro Processing Boundary
Vertex AI enforces **Tenant & Data Governance Boundaries**:

1. **Pre-Inference Sanitization:**
   - Before submitting vehicle inspection photos to Gemini 1.5 Pro / Flash for damage appraisal, the backend strips all metadata tags (EXIF GPS coordinates, customer contract numbers).
2. **Enterprise Data Boundary:**
   - Appraiso leverages Google Cloud Vertex AI under Google Cloud's Enterprise Privacy Terms:
     - Customer data, prompts, and visual inputs are **never** used to train, retrain, or improve Google foundation models.
     - Model inference executes within the project's selected region (`us-central1`), ensuring data residency compliance.

---

## 4. Evaluation: Available Baseline vs. Audit Requirements

### 4.1 What Is Currently Available in the Codebase?
- `infra/storage.tf`: Declares separate `evidence_bucket` (`DC-01`) and `quarantine_bucket` (`DC-12`) with distinct lifecycle rules and runtime IAM.
- `infra/sql.tf`: Declares Cloud SQL instance with `ipv4_enabled = false`, `private_network`, and `ssl_mode = ENCRYPTED_ONLY`.
- `infra/secrets.tf`: Declares 10 individual secret resources with discrete per-secret IAM access bindings.
- `CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv`: Maps all 13 tables to data classes and primary keys.

### 4.2 Is What Is Available Enough?
**NO. On its own, raw Terraform resources do not satisfy an auditor for CIS Safeguard 3.12.**

### 4.3 Why Is It Not Enough? What Is Genuinely Required?
Enterprise auditors (SOC 2 Type II, ISO 27001, CIS Controls v8.1) look for **demonstrable governance and verifiable boundaries**, specifically:

1. **Formal Architectural Standard (This Specification):**
   - Auditors require documented proof of *why* and *how* assets are segmented by sensitivity tier, explaining the boundary between untrusted inputs, trusted evidence, and sensitive PII.
2. **Granular Data Segmentation Matrix (`CIS_3_12_DATA_SEGMENTATION_MATRIX.csv`):**
   - A comprehensive inventory mapping every resource, its sensitivity tier, storage asset, compute engine, network perimeter, encryption boundary, IAM perimeter, and cross-boundary validation rules.
3. **Automated Verification Script (`verify_cis_3_12_data_segmentation.py`):**
   - An automated test tool that programmatically inspects the infrastructure code and system configurations to prove that:
     - Storage buckets are physically isolated and enforce Uniform Bucket-Level Access and Public Access Prevention.
     - Cloud SQL is locked down to private IP only with zero internet route.
     - Secret Manager grants only discrete secret permissions without blanket wildcard access.
     - Vector database collections exclude customer PII.
     - Ephemeral container compute is isolated from persistent storage.
4. **Machine-Readable & Human-Readable Audit Proofs:**
   - Standardized JSON (`CIS_3_12_DATA_SEGMENTATION_PROOF.json`) and Markdown (`CIS_3_12_DATA_SEGMENTATION_PROOF.md`) reports providing timestamped, reproducible compliance validation.
5. **Dynamic Cloud Discovery Script (`fetch_cis_3_12_data_segmentation.py`):**
   - Dual-mode script that evaluates local baselines safely today (zero GCP mutations) and queries live GCP APIs when credentials are provided in the target cloud environment next week.

---

## 5. Negative Boundary Testing & Cross-Tier Enforcement

To validate that segmentation is actively enforced, the DevSecOps pipeline executes negative boundary validation checks:

| Boundary Test Case | Tested Path | Expected Security Enforcement | Validation Mechanism |
| :--- | :--- | :--- | :--- |
| **TEST-SEG-01** | Dealer direct access to Evidence bucket | **HTTP 403 Forbidden** | UBLA & Public Access Prevention block unauthenticated access. |
| **TEST-SEG-02** | External Internet connection to Cloud SQL | **Connection Refused / Drop** | Public IPv4 disabled (`ipv4_enabled = false`); zero public gateway. |
| **TEST-SEG-03** | Unencrypted TDS connection to Cloud SQL | **Handshake Rejected** | `ssl_mode = ENCRYPTED_ONLY` rejects plaintext connections. |
| **TEST-SEG-04** | Backend SA accessing Cloud DLP surrogate key | **IAM 403 Permission Denied** | Discrete IAM binding restricts secret strictly to DLP Service Agent. |
| **TEST-SEG-05** | Direct query to `AppraisoAuditEvents` executing `UPDATE` | **SQL Error 50001 (Rolled Back)** | Tamper-proof trigger `trg_AppraisoAuditEvents_Immutability` aborts execution. |
| **TEST-SEG-06** | Querying Qdrant vector database for Customer SSN / VIN | **Payload Field Not Found** | Qdrant schema restricts vector payloads to damage labels and bounding boxes. |

---

## 6. Audit & Compliance Verification Procedure

To verify compliance with CIS Safeguard 3.12:
1. Run the automated verification script:
   ```bash
   python scripts/verify_cis_3_12_data_segmentation.py
   ```
2. Confirm that all 7 segmentation checks evaluate to `COMPLIANT`.
3. Inspect `CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_PROOF.md` for auditor sign-off.
4. When testing against live cloud infrastructure next week:
   ```bash
   python scripts/fetch_cis_3_12_data_segmentation.py --project-id smart-audit-engine-npd
   ```

---
*MSXI Appraiso DevSecOps — Ensuring Uncompromising Data Security and CIS Controls v8.1 Compliance.*
