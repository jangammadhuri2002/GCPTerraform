# CIS Controls v8.1 — Technical Data Inventory & Network Flows (CIS 3.2, 3.6, 3.8)

**Document Reference:** `APPRAISO-CIS-DATA-INVENTORY-FLOWS-001`  
**Applicable Controls:** CIS 3.1, CIS 3.2, CIS 3.3, CIS 3.4, CIS 3.6, CIS 3.7, CIS 3.8, CIS 3.10, CIS 3.11, CIS 3.13, CIS 3.14  
**Target Environments:** DEV (`newaiproject-510015`), NPD (`smart-audit-engine-npd`), QA (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`)  
**Status:** AUDIT READY & COMPLIANCE VALIDATED  

---

## 1. Executive Summary & Architecture Topology

This specification connects Appraiso Data Classification IDs (`DC-01` to `DC-22`) directly to live Google Cloud Platform (GCP) resources, database tables, storage buckets, network flow pathways, and access controls.

### Visual Data Flow & Storage Topology

```mermaid
flowchart TD
    subgraph ClientLayer["1. Client Layer (End-User Devices)"]
        Dealer["Dealership Mobile / Tablet\n(HTML5 In-Memory Stream)"]
        Auditor["Auditor Workstation\n(MSXI Intune BitLocker)"]
    end

    subgraph IngressLayer["2. Edge & Ingress Security"]
        LB["Cloud Armor WAF &\nGlobal HTTPS Load Balancer\n(TLS 1.3 / Port 443)"]
        SignURL["GCS V4 Signed Upload\n(15-min Ephemeral TTL)"]
    end

    subgraph StorageLayer["3. Cloud Storage Repositories"]
        Evidence["gs://...-appraiso-evidence\n(DC-01: 365d Retention)"]
        Quarantine["gs://...-appraiso-quarantine\n(DC-12: 30d Retention)"]
        StaticAssets["gs://...-appraiso-static-assets\n(DC-21: Public OEM Logos)"]
        TFState["gs://...-tfstate\n(DC-11: 30d Version Purge)"]
    end

    subgraph ComputeLayer["4. Application Runtime (Private VPC)"]
        CloudRun["Cloud Run Backend API\n(Runtime SA: appraiso-backend)"]
    end

    subgraph DatabaseLayer["5. Private Database & Vector Stores"]
        SQL["Cloud SQL Server (DC-04, 02, 07)\n(Private IP / Port 1433 / SSL Enforced)"]
        Qdrant["Qdrant Vector DB (DC-05)\n(Internal VM / Port 6333 / TLS)"]
        SecretMgr["Secret Manager (DC-08)\n(10 Secrets / 90d Rotation)"]
    end

    subgraph ExternalServices["6. AI & Identity Services"]
        VertexAI["Google Vertex AI\n(Gemini 1.5 Pro Multimodal)"]
        EntraID["Microsoft Entra ID / SSO\n(OIDC MFA Authentication)"]
    end

    subgraph AuditDLP["7. Continuous Audit & DLP Layer"]
        LogSink["Cloud Logging Compliance Sink"]
        DLP["Cloud DLP Profiling Engine\n(Monthly 8 infoTypes)"]
    end

    Dealer -->|FLOW-01: Direct Upload| SignURL --> Evidence
    Dealer -->|FLOW-02: Auth Challenge| EntraID
    Dealer -->|FLOW-03: Ingress API| LB --> CloudRun
    CloudRun -->|FLOW-04: Private TDS| SQL
    CloudRun -->|FLOW-05: Similarity Search| Qdrant
    CloudRun -->|FLOW-06: AI Vision Prompt| VertexAI
    CloudRun -->|FLOW-07: Fetch Keys| SecretMgr
    CloudRun -->|Audit Logs| LogSink -->|FLOW-08: Batch Export| Evidence
    DLP -->|FLOW-09: Monthly Scan| Evidence
    DLP -->|Monthly Scan| Quarantine
```

---

## 2. In-Detail Data Stores Inventory (Where Data Sits at Rest)

📄 **Exported CSV Format:** [`CIS3Files/CIS_3_DATA_STORES_INVENTORY.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_DATA_STORES_INVENTORY.csv)

| Category ID | Data Category Name | Classification Tier | Storage Service / Engine | Resource Address / Name | Primary Data Fields Stored | Retention & Disposal | Encryption & Access Locks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`DC-01`** | **Photo & Video Evidence** | **Confidential** | Google Cloud Storage | `gs://${PROJECT}-appraiso-evidence-${ENV}` | 360-spin exterior, interior, odometer & VIN photos | 365 Days (`daysSinceCustomTime: 365`) + 7d soft-delete | GMEK AES-256, PAP = enforced, UBLA = true, 0 public users |
| **`DC-02`** | **Dealership Users (PII)** | **Restricted (PII)** | Cloud SQL (MS SQL) | `dbo.DealerUsers`, `dbo.Users` | FullName, Email, Phone, LastLoginIP, PasswordHash | Active employment + 6 years; Stored proc PII anonymization | GMEK AES-256 + TDE, Private VPC IP only, SSL Enforced |
| **`DC-03`** | **Dealer Master Directory** | **Confidential** | Cloud SQL (MS SQL) | `dbo.Dealers`, `dbo.DealerDetails` | DealerCode, LegalBusinessName, Address, VATNumber | Contract + 6 years; SQL status deprecation & cascade purge | Private VPC IP only, SSL Mode = ENCRYPTED_ONLY |
| **`DC-04`** | **Appraisal Metadata** | **Confidential** | Cloud SQL (MS SQL) | `dbo.AppraisalJobs`, `dbo.Jobs` | AppraisalId, VIN, VehicleMake, Model, Year, Mileage | 6 Years (2,190 Days); Stored procedure cascade purge | 30d daily backups, 7d PITR, Private IP, SQL Audit Trigger |
| **`DC-05`** | **AI Vector Embeddings** | **Confidential** | Qdrant Vector Database | `qdrant-${ENV}-vm` (Private IP:6333) | 1536-dimensional dense vector embeddings | 6 Years (Sync w/ SQL); Qdrant REST API Point ID Deletion | Google Persistent Disk AES-256, Port 6333 VPC firewalled |
| **`DC-06`** | **Markets & Localization** | **Internal** | Cloud SQL (MS SQL) | `dbo.Markets`, `dbo.LanguageCodes` | MarketId, CountryCode, DefaultLanguage, OEMStandardId | Permanent platform config; updated on OEM expansion | Private VPC IP only, SSL Mode = ENCRYPTED_ONLY |
| **`DC-07`** | **AI Analysis Details** | **Confidential** | Cloud SQL (MS SQL) | `dbo.AIAnalysisDetails` | DetectedDentsCount, ScratchSeverity, SuggestedLaborHours | 6 Years; cascade-purged with parent AppraisalId | Private VPC IP only, SSL Enforced, Read-only to dealers |
| **`DC-08`** | **Runtime Secrets & Keys** | **Restricted** | Google Secret Manager | `projects/${PROJECT}/secrets/appraiso-*` | Database credentials, API tokens, JWT signing secrets | 90-Day Rotation Schedule; old versions destroyed | Cloud KMS AES-256 Google HSM, least-privilege SA IAM |
| **`DC-09`** | **Audit Logs & Reports** | **Confidential** | Cloud Logging & GCS | `gs://${PROJECT}-appraiso-audit-reports` | Final signed appraisal PDF certificates, audit events | 365 Days in Compliance Bucket / 6 Years for PDF reports | GMEK AES-256, Write-once immutable audit logs |
| **`DC-10`** | **System Traces & Logs** | **Internal** | Google Cloud Logging | `_Default` Log Bucket | Cloud Run stdout/stderr traces, latencies, errors | 30 Days; automated Cloud Logging TTL expiration | In-app PII masking middleware (`***REDACTED***`) |
| **`DC-11`** | **Infrastructure State** | **Internal** | Google Cloud Storage | `gs://${PROJECT}-tfstate` | Terraform remote state files, attribute mappings | 30 Days for noncurrent state versions | UBLA = true, PAP = enforced, restricted to CI/CD pipeline |
| **`DC-12`** | **Quarantine Files** | **Confidential** | Google Cloud Storage | `gs://${PROJECT}-appraiso-quarantine-${ENV}` | Unverified uploads, non-standard files, quarantine items | 30 Days (`age: 30`) + 7d soft-delete | UBLA = true, PAP = enforced, Write-Only intake for SA |
| **`DC-18`** | **Dealer Network Master** | **Confidential** | Cloud SQL (MS SQL) | `dbo.DealerDetails` | DealerCode, LegalBusinessName, BillingAddress | Contract + 6 years; SQL status deprecation | Private VPC IP only, SSL Enforced |
| **`DC-21`** | **OEM Brand Logos** | **Public** | Google Cloud Storage | `gs://${PROJECT}-appraiso-static-assets-${ENV}` | Ford, Volvo, BMW vector SVG/PNG logos, icons | Active OEM Program Duration; manual sunset purge | Public CDN read-only cache; no write access |
| **`DC-22`** | **Auditor Staff Directory**| **Confidential (PII)** | Cloud SQL (MS SQL) | `dbo.AuditorStaff` | StaffId, EmployeeName, AuditorEmail, AssignedOEMs | Active employment duration; SQL deprecation on departure | Private VPC IP only, SSL Enforced, Restricted to HR |

---

## 3. In-Detail Network Data Flows (How Data Travels)

📄 **Exported CSV Format:** [`CIS3Files/CIS_3_DATA_FLOWS_INVENTORY.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_DATA_FLOWS_INVENTORY.csv)

### Flow 1: Dealer Direct Media Upload
* **Source:** Dealer Mobile Tablet / Smartphone Web Browser
* **Destination:** Google Cloud Storage (`gs://${PROJECT}-appraiso-evidence-${ENV}`)
* **Network Path:** Public Internet $\rightarrow$ Google Front End (GFE) direct ingest
* **Port & Protocol:** Port 443 (HTTPS) | **Encryption:** TLS 1.3 (Enforced)
* **Auth:** V4 Pre-Signed Upload URL (15-min TTL generated dynamically by Cloud Run backend via `signBlob`)
* **Payload:** Car inspection photos and videos (`DC-01`, `DC-12`). Transmitted via HTML5 in-memory stream; **zero unencrypted files saved to tablet disk**.

### Flow 2: User Authentication & Single Sign-On (SSO)
* **Source:** Dealer Browser / Auditor Laptop
* **Destination:** Microsoft Entra ID / Google Identity Platform
* **Network Path:** Public Internet via HTTPS | **Port:** Port 443 (HTTPS)
* **Encryption:** TLS 1.3 (Enforced)
* **Auth:** OAuth 2.0 / OpenID Connect (OIDC) Multi-Factor Authentication (MFA)
* **Payload:** User login challenge and credentials (`DC-02`). Returns signed RS256 JWT ID token to client.

### Flow 3: Application Ingress API Traffic
* **Source:** Dealer Web Client / Mobile Application
* **Destination:** Google Cloud Run Backend API
* **Network Path:** Public Internet $\rightarrow$ Global External HTTPS Load Balancer + Cloud Armor WAF $\rightarrow$ Cloud Run
* **Port & Protocol:** Port 443 (HTTPS) | **Encryption:** TLS 1.2+ / TLS 1.3 (Google-Managed SSL Certificate)
* **Auth:** Bearer JWT Session Token verified by Cloud Run auth middleware
* **Payload:** Vehicle VIN, trim parameters, appraisal workflow commands (`DC-04`, `DC-06`, `DC-18`).

### Flow 4: Database Query & Transaction Flow
* **Source:** Google Cloud Run Backend Container
* **Destination:** Google Cloud SQL (Microsoft SQL Server 2019 Standard)
* **Network Path:** Internal Private VPC Network via Serverless VPC Access Connector
* **Port & Protocol:** Port 1433 (TDS) | **Encryption:** TLS 1.2+ Enforced (`ssl_mode = "ENCRYPTED_ONLY"`)
* **Auth:** SQL Server Master/App credentials retrieved securely from Secret Manager
* **Payload:** Appraisal records, dealer details, and immutable audit events written to `dbo.AppraisoAuditEvents`. **Zero public IP address**.

### Flow 5: Vector Similarity Search Flow
* **Source:** Google Cloud Run Backend Container
* **Destination:** Qdrant Vector Database VM
* **Network Path:** Internal Private VPC Subnet | **Port:** Port 6333 (HTTP/gRPC)
* **Encryption:** TLS Enforced
* **Auth:** API Key Authentication (`qdrant-api-key` retrieved from Secret Manager)
* **Payload:** 1536-dimensional dense vector embeddings (`DC-05`) representing vehicle damage characteristics.

### Flow 6: Multimodal AI Damage Inspection Flow
* **Source:** Google Cloud Run Backend Container
* **Destination:** Google Vertex AI (Gemini 1.5 Pro / Multimodal Vision API)
* **Network Path:** Private Google APIs (Private Google Access internal backbone)
* **Port & Protocol:** Port 443 (HTTPS) | **Encryption:** TLS 1.3 Enforced
* **Auth:** Google IAM Service Account OAuth2 Bearer Token (`appraiso-backend SA`)
* **Payload:** GCS evidence URIs and inspection prompts (`DC-01`, `DC-07`). Prompts are stateless and never used for foundation model training.

### Flow 7: Runtime Credential Retrieval Flow
* **Source:** Google Cloud Run Backend Container
* **Destination:** Google Secret Manager API
* **Network Path:** Private Google APIs (Private Google Access internal backbone)
* **Port & Protocol:** Port 443 (HTTPS) | **Encryption:** TLS 1.3 Enforced
* **Auth:** `roles/secretmanager.secretAccessor` bound strictly to `appraiso-backend SA`
* **Payload:** Decrypted database passwords, API tokens, and JWT session secrets (`DC-08`) injected directly into container RAM buffers.

### Flow 8: Asynchronous Audit Log Export Flow
* **Source:** Google Cloud Logging Compliance Sink
* **Destination:** Google Cloud Storage (`gs://${PROJECT}-appraiso-evidence-${ENV}/log-archive/`)
* **Network Path:** Internal Google Cloud logging pipeline (Async Batch Sink)
* **Encryption:** Google Internal Backbone Encryption (AES-256)
* **Auth:** Unique Sink Service Account with `roles/storage.objectCreator`
* **Payload:** Cloud Audit Logs, Data Access events, and container traces (`DC-09`, `DC-10`).

### Flow 9: Sensitive Data Protection (DLP) Discovery Profiling
* **Source:** Sensitive Data Protection (Cloud DLP) Service Agent
* **Destination:** Google Cloud Storage (Evidence & Quarantine Buckets)
* **Network Path:** Internal Google Cloud DLP inspection pipeline
* **Encryption:** Google Internal Backbone Encryption (AES-256)
* **Auth:** `service-<NUM>@dlp-api.iam.gserviceaccount.com` (`roles/storage.objectViewer`)
* **Payload:** Scans storage objects and exported logs monthly for 8 PII infoTypes (VIN, Email, SSN, Credit Cards).

### Flow 10: Automated Secret Rotation Alert Flow
* **Source:** Google Cloud Secret Manager
* **Destination:** Google Cloud Pub/Sub Topic $\rightarrow$ Backend Cloud Run
* **Network Path:** Internal Google Cloud Pub/Sub push notification pipeline | **Port:** 443 (HTTPS)
* **Encryption:** TLS 1.3 Enforced
* **Auth:** OIDC Service Account Token verification (`pubsub-oidc-secret`)
* **Payload:** 90-day secret rotation trigger alert metadata (`DC-08`).

### Flow 11: Automated Data Disposal Execution Flow
* **Source:** Google Cloud Scheduler / SQL Cron
* **Destination:** Google Cloud SQL Database
* **Network Path:** Internal Private VPC Network via Serverless VPC Access | **Port:** 1433 (TDS)
* **Encryption:** TLS 1.2+ Enforced
* **Auth:** DBA Execution Role (`EXEC dbo.sp_Appraiso_Data_Disposal_Routine`)
* **Payload:** Cascade-purges completed appraisals > 6 years and permanently anonymizes offboarded dealer user PII (`DC-02`, `DC-04`).

---

## 4. Master File Index

| Document / Matrix | File Location | Format |
| :--- | :--- | :---: |
| **Data Stores Detailed Inventory** | [`CIS3Files/CIS_3_DATA_STORES_INVENTORY.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_DATA_STORES_INVENTORY.csv) | **CSV** |
| **Network Data Flows Detailed Inventory** | [`CIS3Files/CIS_3_DATA_FLOWS_INVENTORY.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_DATA_FLOWS_INVENTORY.csv) | **CSV** |
| **Full Combined Text Specification** | [`CIS3Files/CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt) | **TXT** |
| **Master Technical Architecture Document** | [`docs/CIS_3_TECHNICAL_DATA_INVENTORY.md`](file:///d:/appraiso-demo/docs/CIS_3_TECHNICAL_DATA_INVENTORY.md) | **Markdown** |
| **Retention & Disposal Matrix** | [`CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv) | **CSV** |
