# Appraiso Target Infrastructure Implementation & Safeguard Linkage Plan
## Implementing CIS Controls v8.1 (Data Protection 3.1 to 3.14) Across Cloud SQL, Cloud Storage, PostgreSQL/Qdrant Vector Service, Cloud Logging, and Secret Manager

---

### Document Control
- **Document Reference:** `APPRAISO-CIS-NEW-INFRA-ROLLOUT-001`
- **Standard:** CIS Controls v8.1 Category 3: Data Protection (Safeguards 3.1 – 3.14)
- **Target Infrastructure Stack:**
  1. **Google Cloud SQL** (Relational Core Engine: Users, Dealers, Appraisals, Damage Findings, Immutable Audit Ledger)
  2. **Google Cloud Storage (GCS)** (Evidence, Quarantine, Report Dossiers, Compliance Log Archive, Staging)
  3. **PostgreSQL / Qdrant Vector Service on GCP** (Cloud SQL for PostgreSQL with `pgvector` / Managed Qdrant for 1536-dim vehicle damage embeddings)
  4. **Google Cloud Logging & Cloud Audit Logs** (Data Access Logs, Org Sinks, Central Locked Bucket, SIEM Sensor)
  5. **Google Cloud Secret Manager** (Canonical Credentials, API Keys, HSM Encryption, 90-Day Rotation)
- **Target Environments:** DEV (`smart-audit-engine-npd`), UAT (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`)
- **Author:** Miracle Software Systems / Appraiso DevSecOps Architecture Team

---

## 1. Executive Architecture Topology

```mermaid
flowchart TD
    subgraph IngressPerimeter["External Ingress Perimeter"]
        Client["Dealer Mobile / Auditor Browser"]
        LB["Regional HTTPS Load Balancer\n+ Cloud Armor WAF (TLS 1.3)"]
        Entra["Microsoft Entra ID / Identity Platform\n(MFA Authentication)"]
    end

    subgraph AppTier["Serverless Application & Compute Perimeter (Private VPC)"]
        CloudRunApp["Appraiso App (Cloud Run)\nWeb API & Ingestion"]
        Worker["Appraiso AI Worker (Cloud Run)\nInternal Ingress Only"]
        Vertex["Google Vertex AI\nGemini 3.5 Flash Multimodal"]
    end

    subgraph StorageTier["Target Data Stores & State Infrastructure"]
        GCS["Cloud Storage (GCS)\n• Evidence (365d, CMEK)\n• Quarantine (30d)\n• Reports (6y)\n• Compliance Logs (365d Locked)"]
        CloudSQL["Google Cloud SQL\n(Private IP, TLS ENCRYPTED_ONLY)\n• Relational Tables\n• Immutable Audit Ledger"]
        VectorDB["PostgreSQL + pgvector / Qdrant on GCP\n(Private IP, HTTPS 6333 / TDS 5432)\n• 1536-dim Embeddings\n• Strict PII Exclusion"]
        Secrets["Google Secret Manager\n• 10 Managed Secrets\n• 90-Day Rotation Schedule"]
        CloudLogging["Google Cloud Logging\n• Data Access Audit Logs\n• Aggregated Export Sinks\n• LevelBlue MSSP Egress"]
    end

    Client -->|HTTPS 443| LB --> CloudRunApp
    Client -.->|OIDC / MFA| Entra
    CloudRunApp -->|Fetch Secrets| Secrets
    Worker -->|Fetch Secrets| Secrets
    CloudRunApp -->|Pre-Signed V4 URL| GCS
    Client -->|Direct Binary PUT| GCS
    CloudRunApp -->|Private TDS 1433/5432| CloudSQL
    CloudRunApp -->|Pub/Sub Push| Worker
    Worker -->|HTTPS 6333 / SQL| VectorDB
    Worker -->|Multimodal Prompt| Vertex
    Vertex -->|Internal gs:// Read| GCS
    Worker -->|Persist Findings| CloudSQL

    %% Security & Telemetry Linkages
    GCS -->|Audit Logs| CloudLogging
    CloudSQL -->|Audit Logs| CloudLogging
    Secrets -->|Audit Logs| CloudLogging
    CloudLogging -->|Org Sink| GCS
```

---

## 2. Target Resource Configuration Matrix

| Resource | Service Architecture | Network Perimeter | Encryption at Rest | Encryption in Transit | Authentication & Access |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Google Cloud SQL** | PostgreSQL 16 or MS SQL Server Standard (HA Regional) | Private IP only (`10.x.x.x`), Serverless VPC Access Connector, zero public IPv4 | Google-managed AES-256 + TDE / CMEK; automated daily backups | `ssl_mode = ENCRYPTED_ONLY` (TLS 1.2+ mandatory) | IAM DB Authentication + Master/App secrets in Secret Manager |
| **Google Cloud Storage** | Multi-bucket tiered architecture (Evidence, Quarantine, Reports, Compliance Logs) | Uniform Bucket-Level Access (`UBLA = true`), Public Access Prevention (`PAP = enforced`) | Google AES-256 default + CMEK (Cloud KMS) with 90-day key rotation | TLS 1.3 enforced on Google edge API endpoints | V4 Pre-Signed URLs ($\le$ 15-min TTL) + Scoped IAM Service Accounts |
| **PostgreSQL + pgvector / Qdrant** | Cloud SQL PostgreSQL with `pgvector` extension OR Qdrant Compute Engine cluster | Internal Private VPC Subnet; Port 5432 or 6333 firewalled exclusively to AI Worker | Persistent Disk AES-256; optional CSEK (Customer-Supplied Keys) | TLS 1.2+ mandatory over private IP connection | Dedicated Worker DB credentials / Qdrant API key from Secret Manager |
| **Google Secret Manager** | 10 Canonical Application Secrets (DB credentials, API keys, JWT secrets) | Private Google Access (PGA) / Private Service Connect (PSC) | Cloud KMS Hardware Security Modules (HSMs) AES-256 | HTTPS / TLS 1.3 enforced over Google API | Granular `roles/secretmanager.secretAccessor` bound to named SAs |
| **Google Cloud Logging** | Cloud Audit Logs (Admin, System, Data Access) + Central Compliance Sink | Internal Google logging infrastructure with VPC Service Controls | Google-managed encryption; 365-day WORM retention lock | Internal Google ALTS + TLS 1.3 | Log sink service writer identity + Pub/Sub pull subscriber |

---

## 3. Safeguard-by-Safeguard Implementation Across the 5 Target Resources

### CIS 3.1: Establish and Maintain a Data Management Process
- **Cloud SQL:** Classify all relational tables and map the enterprise data owner (Appraiso InfoSec) and legal retention duration (6 years post-transaction).
- **Storage Buckets:** Define lifecycle governance per bucket (quarantine = 30d, evidence = 365d, reports = 6 years, compliance log archive = 365d object lock).
- **PostgreSQL / Qdrant:** Establish operational policy restricting vector collections exclusively to mathematical float arrays; zero PII allowed.
- **Secret Manager:** Establish 90-day rotation procedures, emergency revocation playbooks, and key custody ownership.
- **Cloud Logging:** Document logging retention tiers (30-day operational traces vs 365-day compliance data access logs).

### CIS 3.2: Establish and Maintain a Data Inventory
- **Cloud SQL:** Maintain an automated dictionary of all tables, columns, primary keys, data types, and sensitivity classifications.
- **Storage Buckets:** Catalog all bucket URIs, storage classes, regions, CMEK key references, and retention periods.
- **PostgreSQL / Qdrant:** Inventory vector collections (e.g., `audit_inspections`, `damage_patterns`), vector dimensionality (1536), and parent appraisal linkage.
- **Secret Manager:** Inventory all 10 canonical secret IDs, current version numbers, creation dates, and rotation timestamps.
- **Cloud Logging:** Inventory all 13 log streams, export sinks, destinations, and filter expressions.

### CIS 3.3: Configure Data Access Control Lists
- **Cloud SQL:** Disable public IP completely (`ipv4_enabled = false`). Provision database users with least-privilege roles (`db_datareader`, `db_datawriter`); disable default `sa` or superuser accounts.
- **Storage Buckets:** Enforce `uniform_bucket_level_access = true` and `public_access_prevention = "enforced"`. Reject all public principals (`allUsers`, `allAuthenticatedUsers`).
- **PostgreSQL / Qdrant:** Apply VPC firewall ingress rules allowing traffic on Port 5432/6333 strictly from the `appraiso-ai-worker` subnet/service account.
- **Secret Manager:** Apply granular IAM bindings: grant `roles/secretmanager.secretAccessor` only on the specific secret needed by each service account.
- **Cloud Logging:** Restrict log viewing access to designated Security Operations (SecOps) principals; restrict sink management to Cloud Admins.

### CIS 3.4: Enforce Data Retention
- **Cloud SQL:** Retain completed appraisals and repair records for exactly 6 years (2,190 days). Retain daily automated backups for 30 days with 7-day Point-in-Time Recovery (PITR).
- **Storage Buckets:** Configure GCS Object Lifecycle Management rules:
  - Evidence Bucket: `daysSinceCustomTime = 365` -> Delete.
  - Quarantine Bucket: `age = 30` -> Delete.
  - Report Bucket: Transition to `ARCHIVE` storage class after 365 days; delete after 6 years (2,190 days).
  - Soft-Delete: 7-day retention grace window across all buckets before permanent physical block overwriting.
- **PostgreSQL / Qdrant:** Synchronize vector record lifecycles with parent appraisal records; purge vectors upon parent appraisal expiration.
- **Secret Manager:** Retain previous secret versions for 30 days after rotation to support rolling application redeployments, then destroy.
- **Cloud Logging:** Route Data Access logs to a dedicated compliance bucket configured with a 365-day Retention Policy and Bucket Lock.

### CIS 3.5: Securely Dispose of Data
- **Cloud SQL:** Execute scheduled stored procedure (`dbo.sp_Appraiso_Data_Disposal_Routine` or PostgreSQL equivalent) to cascade-delete expired records and overwrite user PII with cryptographic SHA-256 hashes (GDPR Article 17).
- **Storage Buckets:** Use native GCS lifecycle execution for irreversible physical deletion. Ensure soft-delete periods automatically expire into zeroed blocks.
- **PostgreSQL / Qdrant:** Execute collection point deletion API (`/collections/{name}/points/delete` or `DELETE FROM vehicle_embeddings WHERE appraisal_id = ...`) to purge vector records.
- **Secret Manager:** Execute secret version destruction (`gcloud secrets versions destroy`) upon rotation, triggering Google Cloud HSM cryptographic zeroization.
- **Cloud Logging:** Expire log records via Cloud Logging log bucket retention settings (30 days for `_Default`, 365 days for compliance bucket).

### CIS 3.6: Encrypt Data on End-User Devices & Enforce Standard
- **Enterprise Endpoint Standard:** Dealer mobile devices and auditor laptops access the platform strictly via HTTPS web browsers.
- **Zero Local Data Architecture:** Media uploads stream directly from memory into GCS via V4 Pre-Signed PUT URLs. No unencrypted vehicle images or customer details are stored on local client storage drives.
- **Workstation Governance:** Corporate devices managed via Microsoft Intune MDM with mandatory BitLocker/FileVault full-disk encryption.

### CIS 3.7: Establish and Maintain a Data Classification Scheme
- **4-Tier Classification Scheme:**
  1. **Public:** Program logos, branding, static marketing assets.
  2. **Internal:** System operational logs, application configuration, locale dictionaries.
  3. **Confidential:** Vehicle appraisal media, VINs, inspection damage findings, vector embeddings, certified appraisal PDF dossiers.
  4. **Restricted:** User PII (names, phone numbers, email addresses, login IPs), database master credentials, API private keys, audit event tamper ledgers.
- **Mapping:** Every database table, GCS bucket, secret, and vector collection is tagged with its formal classification label.

### CIS 3.8: Document Data Flows (Target Architecture)
- **30 Target-State Flows (`F01` to `F30`):**
  - External Ingress: Browser -> Regional LB + Cloud Armor -> Appraiso App (`F01`, `F02`).
  - Auth: Browser -> Identity Platform / Entra ID (`F03`, `F04`).
  - Intake: Browser -> GCS Evidence Bucket via V4 Signed URL (`F07`) or Node Proxy (`F08`).
  - Relational: App -> Cloud SQL over Private IP TDS/TLS (`F09`).
  - Work Dispatch: App -> Pub/Sub topic (`F10`) -> AI Worker push (`F11`).
  - AI Isolation: Worker -> Cloud SQL (`F12`), Worker -> Qdrant/PostgreSQL (`F13`), Worker -> Vertex AI (`F14`).
  - Multimodal Ingest: Vertex AI -> GCS via internal `gs://` read (`F15`).
  - Secrets: App & Worker -> Secret Manager (`F16`).
  - Notifications & Reports: App -> Mailgun (`F17`), App/Worker -> Report Bucket (`F18`).
  - Retrieval: Authorized Browser -> GCS V4 Signed GET (`F19`).
  - Detective Pipeline: GCS Finalized Event -> Inspection Jobs (`F20`) -> FFmpeg temp frames (`F21`) -> Speech-to-Text (`F22`) -> Cloud DLP (`F23`) -> Findings logged (`F24`).
  - Security Telemetry: Cloud Logging -> Central Pub/Sub (`F25`) -> LevelBlue Sensor (`F26`).
  - Host & Admin: MDE telemetry (`F27`), IAP SSH to DB/Qdrant (`F28`), Cloud Build CI/CD (`F29`), and Recovery Storage (`F30`).
- **Governance:** Annual review mandate + 6 material change triggers.

### CIS 3.9: Encrypt Data on Removable Media
- **Cloud Infrastructure Boundary:** Cloud SQL, Cloud Storage, PostgreSQL/Qdrant, Secret Manager, and Cloud Logging reside entirely in Google Cloud data centers where physical removable media is strictly prohibited.
- **Policy Enforcement:** Direct database exports and bucket downloads to USB drives are blocked; corporate laptops enforce USB mass storage blocking via MSXI MDM.

### CIS 3.10: Encrypt Sensitive Data in Transit
- **Cloud SQL:** Set `ip_configuration.ssl_mode = "ENCRYPTED_ONLY"`. Force all connections over TLS 1.2+ with modern cipher suites. Reject plaintext TDS/PostgreSQL connections.
- **Storage Buckets:** Google Cloud edge proxies strictly enforce HTTPS / TLS 1.2+ for all bucket operations. Plaintext HTTP requests receive an immediate 403 Forbidden. Pre-signed URLs mandate HTTPS.
- **PostgreSQL / Qdrant:** Enforce TLS encryption for all gRPC and REST connections over the internal VPC.
- **Secret Manager:** All API interactions use HTTPS TLS 1.3 over Google internal network endpoints.
- **Cloud Logging:** Log sinks transmit events over Google's internal Application Layer Transport Security (ALTS) and TLS 1.3.

### CIS 3.11: Encrypt Sensitive Data at Rest
- **Cloud SQL:** All database persistent storage, transaction logs, and automated daily backups are encrypted at rest using AES-256. Cloud KMS CMEK keys can be attached for customer-managed encryption.
- **Storage Buckets:** Encrypt 100% of stored objects and metadata using AES-256. Primary evidence and report buckets utilize Customer-Managed Encryption Keys (CMEK) with automated 90-day key rotation schedules.
- **PostgreSQL / Qdrant:** Persistent disks utilize AES-256 Google-managed or Customer-Supplied Encryption Keys (CSEK).
- **Secret Manager:** Secret payloads are encrypted at rest using Google Cloud KMS Hardware Security Modules (HSMs) FIPS 140-2 Level 3 validated.
- **Cloud Logging:** Log buckets are encrypted with AES-256 at rest.

### CIS 3.12: Segment Data Processing and Storage Based on Sensitivity
- **Storage Buckets:** Physically segregate untrusted media (`quarantine` bucket) from validated inspection assets (`evidence` bucket) and public web assets (`static-assets` bucket).
- **Cloud SQL:** Isolate database within a private VPC subnet. Enforce schema separation: separate application tables (`dbo.Appraisals`) from sensitive identity tables (`dbo.DealerUsers`) and security ledgers (`dbo.AppraisoAuditEvents`).
- **PostgreSQL / Qdrant:** Strictly isolate the vector database from PII. The vector database stores only numerical vectors and non-PII labels (e.g., `dent`, `scratch`, `bumper`), referencing Cloud SQL by UUID.
- **Secret Manager:** Segregate runtime secrets by environment (`dev`, `qa`, `prod`) and service tier, enforcing separate IAM accessor boundaries.
- **Compute Isolation:** Cloud Run services run in gVisor sandboxes; `appraiso-ai-worker` is placed behind internal-only ingress.

### CIS 3.13: Deploy a Data Loss Prevention (DLP) Solution
- **Sensitive Data Protection (Cloud DLP):**
  - Deploy `appraiso-pii-inspection-template` configured for 8 infoTypes (`EMAIL_ADDRESS`, `PERSON_NAME`, `PHONE_NUMBER`, `STREET_ADDRESS`, `US_DRIVERS_LICENSE_NUMBER`, `US_SOCIAL_SECURITY_NUMBER`, `CREDIT_CARD_NUMBER`, `VEHICLE_IDENTIFICATION_NUMBER`).
  - Deploy Discovery Profiling across GCS evidence buckets to continuously inspect newly finalized objects.
  - Run targeted profiling scans against Cloud SQL and PostgreSQL tables containing user PII (`dbo.DealerUsers`, `dbo.Dealers`, `dbo.AuditorStaff`).
  - Detective inspection pipeline scans extracted video frames and audio transcripts before final appraisal certification.

### CIS 3.14: Log Sensitive Data Access
- **Infrastructure Logging:** Enable Google Cloud Audit Data Access logs across:
  - `storage.googleapis.com` (`DATA_READ`, `DATA_WRITE`)
  - `secretmanager.googleapis.com` (`DATA_READ`, `DATA_WRITE`)
  - `sqladmin.googleapis.com` (`DATA_READ`, `DATA_WRITE`)
- **Central Compliance Sink:** Create an organization/project log sink routing Data Access logs to a central GCS bucket locked for 365 days (WORM compliance).
- **Application Database Ledger:** Implement an immutable audit table in Cloud SQL (`dbo.AppraisoAuditEvents`) logging every read/write to sensitive records (actor, timestamp, IP, target record, action), protected by an `INSTEAD OF UPDATE, DELETE` security trigger preventing tampering.

---

## 4. The Golden Thread: How Every Safeguard Links Together

The 14 safeguards form an unbroken chain of custody and defense-in-depth across the 5 target resources:

```mermaid
flowchart LR
    CIS37["CIS 3.7\nClassification"] --> CIS32["CIS 3.2\nInventory"]
    CIS32 --> CIS38["CIS 3.8\nData Flows"]
    CIS38 --> CIS33["CIS 3.3 / 3.12\nAccess & Seg."]
    CIS33 --> CIS310["CIS 3.10 / 3.11\nEncryption"]
    CIS310 --> CIS34["CIS 3.4 / 3.5\nRetention & Purge"]
    CIS34 --> CIS313["CIS 3.13\nDLP Inspection"]
    CIS313 --> CIS314["CIS 3.14\nAudit Logging"]
    CIS314 --> CIS31["CIS 3.1 / 3.6\nGovernance"]
```

### The 7 Core Linkages:
1. **Classification (3.7) $\rightarrow$ Inventory (3.2):** Classification labels (`Confidential`, `Restricted`) determine how resources are cataloged in Cloud SQL, GCS, PostgreSQL/Qdrant, and Secret Manager.
2. **Inventory (3.2) $\rightarrow$ Data Flows (3.8):** You cannot document data flows without an authoritative inventory of every database, bucket, vector store, and secret store.
3. **Data Flows (3.8) $\rightarrow$ Access Control (3.3) & Segmentation (3.12):** Documenting flows identifies trust boundaries, which dictate where private IP, VPC connectors, UBLA/PAP, and firewall rules must be applied.
4. **Segmentation (3.12) $\rightarrow$ In-Transit (3.10) & At-Rest (3.11) Encryption:** Every segmented flow must enforce TLS 1.3 in transit and AES-256 / CMEK at rest.
5. **Storage Configuration $\rightarrow$ Retention (3.4) & Disposal (3.5):** Retention schedules (30d, 365d, 6y) are directly enforced via GCS lifecycle rules, SQL stored procedures, and vector point deletions.
6. **Active Data Processing $\rightarrow$ DLP (3.13):** Cloud DLP inspection templates actively verify that stored and flowing data conforms to its assigned classification and detects accidental PII spills.
7. **All Access Events $\rightarrow$ Audit Logging (3.14):** Every read of a secret, access to evidence, or query to Cloud SQL generates immutable Data Access audit logs and SQL ledger events, reviewed annually per CIS 3.1.

---

## 5. Step-by-Step Implementation Roadmap

### Phase 1: Foundation & Perimeter (Days 1–3)
1. **Network & VPC Setup:** Provision environment VPCs (`npd`, `qa`, `prd`) with private subnets, Serverless VPC Access connectors, and Private Google Access (PGA).
2. **Regional Load Balancer & WAF:** Deploy Regional External HTTPS Load Balancer with Google-managed SSL certificates (TLS 1.2+) and Cloud Armor security policies.
3. **Identity Federation:** Bind Google Cloud Identity Platform and Microsoft Entra ID with mandatory MFA.

### Phase 2: Storage Buckets & Secrets (Days 4–7)
1. **GCS Buckets:** Deploy evidence, quarantine, report, and temporary buckets with `uniform_bucket_level_access = true` and `public_access_prevention = "enforced"`.
2. **Lifecycle Policies:** Apply GCS lifecycle JSON rules (30d purge on quarantine, 365d on evidence, 24h on temporary, 7d soft-delete).
3. **Secret Manager:** Provision 10 canonical secrets in Secret Manager with 90-day rotation schedules and assign granular `roles/secretmanager.secretAccessor` permissions to application service accounts.

### Phase 3: Relational Database & Vector Service (Days 8–12)
1. **Cloud SQL Deployment:** Provision Cloud SQL (PostgreSQL or SQL Server) with private IP only, `ssl_mode = ENCRYPTED_ONLY`, automated backups, and deletion protection enabled.
2. **Schema & Immutable Ledger:** Deploy database schema DDL, create `dbo.AppraisoAuditEvents` ledger table, and apply the `INSTEAD OF UPDATE, DELETE` tamper-prevention trigger.
3. **PostgreSQL + pgvector / Qdrant Deployment:** Provision the vector service inside the private VPC subnet. Configure firewall rules permitting ingress exclusively from `appraiso-ai-worker`.
4. **Disposal Stored Procedure:** Deploy `sp_Appraiso_Data_Disposal_Routine` to automate 6-year cascade deletions and GDPR PII anonymization.

### Phase 4: Telemetry, DLP & Audit Logging (Days 13–16)
1. **Cloud Audit Logs:** Enable Data Access audit logs for Cloud Storage, Secret Manager, and Cloud SQL Admin.
2. **Compliance Log Bucket:** Provision a dedicated log archive bucket with a 365-day Retention Policy and Bucket Lock (WORM).
3. **Log Sinks & Pub/Sub:** Configure project/organization log sinks routing audit logs to the central Pub/Sub topic and LevelBlue MSSP sensor VM.
4. **Cloud DLP Profiling:** Deploy `appraiso-pii-inspection-template` with 8 infoTypes and attach discovery profiling to GCS evidence buckets and Cloud SQL PII tables.

### Phase 5: Automated Verification & Audit Sign-Off (Days 17–20)
1. **Run Verification Engine:** Execute all automated verification test scripts in `scripts/`:
   - `verify_cis_3_8_data_flows.py`
   - `verify_cis_3_10_in_transit_encryption.py`
   - `verify_cis_3_11_at_rest_encryption.py`
   - `verify_cis_3_12_data_segmentation.py`
   - `verify_cis_3_13_dlp.py`
   - `verify_cis_3_14_audit_logging.py`
2. **Compile Proof Package:** Collect all generated `.json` and `.md` proof artifacts into `CIS3Files/`.
3. **Executive Presentation:** Present `CIS_3_COMPLIANCE_STATUS_DASHBOARD.html` and `Appraiso_Data_Flows_CIS_3.8.pptx` to MSXI Data Owner for formal v1.0 compliance certification.

---
*MSXI Appraiso DevSecOps — Target Infrastructure Implementation Blueprint.*
