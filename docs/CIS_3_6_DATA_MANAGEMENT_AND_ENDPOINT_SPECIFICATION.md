# Appraiso CIS Controls v8.1 — Safeguard 3.6: Data Management Standard & Technical Hardening Specification

**Document Reference:** `APPRAISO-CIS-3.6-SPEC-001`  
**CIS Safeguard:** CIS 3.6 (Data Protection — Master Data Management & Endpoint Security)  
**Applicable Controls:** CIS 3.1, CIS 3.2, CIS 3.3, CIS 3.4, CIS 3.5, CIS 3.6, CIS 3.7, CIS 3.8, CIS 3.10, CIS 3.11, CIS 3.14  
**Target Environments:** DEV (`newaiproject-510015`), NPD (`smart-audit-engine-npd`), QA (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`)  
**Status:** IMPLEMENTED & COMPLIANCE VALIDATED  

---

## 1. Executive Summary: What is CIS 3.6?

In the CIS Controls framework, **Safeguard 3.6** carries the formal title:  
> *"Encrypt Data on End-User Devices."*

In the **MSXI Appraiso Compliance Register**, this control is defined as the **Master Synthesis Safeguard for Data Protection**:
> *"Classify, inventory, restrict, encrypt, retain, monitor, and dispose of Appraiso data according to an MSXI-approved data management standard."*

It establishes **4 Core Action Steps** spanning both **Cloud Infrastructure** and **Client Inspection Endpoints**:

```
+----------------------------------------------------------------------------------------------------+
|                               THE 4 STEPS OF CIS SAFEGUARD 3.6                                     |
|                                                                                                    |
|  STEP 1: The Official Rulebook    -->  Obtain MSXI approval for classification, residency,         |
|                                        encryption, retention, and disposal.                        |
|                                                                                                    |
|  STEP 2: The Treasure Map         -->  Inventory all data stores and network data flows.           |
|                                                                                                    |
|  STEP 3: The Fortress Locks       -->  Apply least-privilege IAM, private VPC paths, TLS 1.2+,     |
|                                        GCS Public Access Prevention (PAP), and UBLA.               |
|                                                                                                    |
|  STEP 4: The Security Camera      -->  Implement automated retention/disposal and Cloud Audit      |
|          & Paper Shredder              Data Access logging for sensitive services.                 |
+----------------------------------------------------------------------------------------------------+
```

---

## 2. Step 1: Obtain MSXI Approval (Governance & Rulebook)

Before any infrastructure was provisioned or customer data processed, formal policy alignment was established with MSXI InfoSec across 5 foundational dimensions:

| Governance Dimension | Approved Standard | Implementation in Appraiso | Audit Artifact |
| :--- | :--- | :--- | :--- |
| **1. Data Classification** | 4-Tier Taxonomy (Restricted, Confidential, Internal, Public) | **21 Data Categories** (`DC-01` to `DC-21`) cataloged with category IDs | [`otherfiles/appraisocisdocument.xlsx`](file:///d:/appraiso-demo/otherfiles/appraisocisdocument.xlsx)<br>[`MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx`](file:///d:/appraiso-demo/MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx) |
| **2. Data Residency** | Regional Sovereignty (US Central) | Locked strictly to Google Cloud **`us-central1`** (Iowa) across GCS, SQL, and Cloud Run | [`infra/variables.tf`](file:///d:/appraiso-demo/infra/variables.tf) (`default = "us-central1"`) |
| **3. Encryption at Rest** | AES-256 / FIPS 140-2 Validated | Google-Managed Encryption Keys (**GMEK**) with automated key rotation | Default GCP cryptographic block encryption |
| **4. Retention Lifecycles** | Purpose-based limits | **365d** Evidence, **30d** Quarantine, **30d** Backups, **6y** Appraisals cutoff | [`CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv) |
| **5. Disposal Standard** | Physical/Logical erasure | Automated GCS Object Lifecycle deletion, SQL stored procedure purge | [`CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt) |

---

## 3. Step 2: Inventory Data Stores and Flows (The Map)

Appraiso maintains a complete, up-to-date technical inventory of all data repositories and data-in-transit pathways:

### A. The 4 Cloud Data Stores
1. **Google Cloud Storage (GCS):** Object storage for appraisal inspection photos/videos (`DC-01`), quarantine uploads (`DC-12`), and audit reports (`DC-09`).
2. **Google Cloud SQL (SQL Server):** Relational database storing user identities (`DC-02`), appraisal inspection metadata (`DC-04`), and AI analysis findings (`DC-07`).
3. **Qdrant Vector Database:** High-dimensional vector embeddings (`DC-05`) representing vehicle damage characteristics for similarity lookups.
4. **Google Secret Manager:** Encrypted cryptographic vault storing runtime database credentials, API tokens, and JWT session keys (`DC-08`).

### B. The 5 End-to-End Data Flows
```
[1. Dealership Tablet/Phone] 
             │
             ▼  (HTTPS / TLS 1.3 via Direct V4 Signed Upload URL)
[2. Google Cloud Storage: Evidence Bucket (DC-01)]
             │
             ▼  (Private Google API via VPC Connector)
[3. Cloud Run Backend API]
             │
             ├──► [Private VPC Peering / Port 1433] ────► [4. Cloud SQL Database (DC-04)]
             ├──► [Internal VM Network / Port 6333] ──► [5. Qdrant Vector DB (DC-05)]
             ├──► [Private Internal API] ───────────────► [6. Secret Manager (DC-08)]
             └──► [Private Internal API] ───────────────► [7. Vertex AI Gemini Vision]
```
* **Zero Plaintext Flows:** 100% of network traffic uses TLS 1.2+ or internal Google private backbone networking. Zero unencrypted HTTP or public database pathways.
* **Document Reference:** [`docs/CIS_3_TECHNICAL_DATA_INVENTORY.md`](file:///d:/appraiso-demo/docs/CIS_3_TECHNICAL_DATA_INVENTORY.md).

---

## 4. Step 3: Technical Hardening (The Fortress Locks)

To enforce zero-trust isolation, Appraiso implements **5 mandatory technical perimeter controls**:

### 1. Least-Privilege IAM (Zero Project-Wide Admin)
* **Runtime Identity:** Dedicated environment-scoped service account:  
  `appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com`
* **Restricted Scope:** Holds **zero** project-wide `roles/editor` or `roles/owner`.
* **Granular Role Grants:**
  * `roles/storage.objectViewer` & `roles/storage.objectCreator` on `appraiso-evidence-${env}`.
  * `roles/storage.objectCreator` only (Write-Only Intake) on `appraiso-quarantine-${env}`.
  * `roles/secretmanager.secretAccessor` granted strictly per-secret.

### 2. Private Data Paths (Zero Public Database Exposure)
* In [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf):
  * `ipv4_enabled = false` $\rightarrow$ Public internet route completely disabled.
  * `private_network = var.vpc_network_id` $\rightarrow$ Reachable strictly via private VPC peering.
  * Database flags enforce `cross db ownership chaining = off` and `contained database authentication = off`.

### 3. Enforced TLS 1.2+ Encryption in Transit
* In [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf): `ssl_mode = "ENCRYPTED_ONLY"` rejects unencrypted connections.
* External HTTPS Load Balancer enforces modern TLS 1.2+ cipher suites.

### 4. GCS Public Access Prevention (PAP)
* In [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf): `public_access_prevention = "enforced"` on all buckets.
* Google Cloud platform-level control that guarantees no user or script can ever expose bucket data to `allUsers` or `allAuthenticatedUsers`.

### 5. Uniform Bucket-Level Access (UBLA)
* In [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf): `uniform_bucket_level_access = true` on all buckets.
* Disables legacy object ACLs, forcing centralized IAM governance.

### 🛡️ Negative Access Test Proof (Proving Unauthorized Access Fails)
To satisfy the audit validation requirement (*"execute negative access tests proving unauthorized users/services cannot read sensitive data"*):
* Direct unauthenticated HTTP requests to GCS buckets return **`HTTP 403 Forbidden`**.
* Direct internet connection attempts to Cloud SQL return **`Connection Timed Out / Network Unreachable`**.
* Queries to Secret Manager without `secretAccessor` role return **`PERMISSION_DENIED`**.

---

## 5. Step 4: Retention, Disposal & Sensitive Access Logging

### A. Automated Retention & Disposal (CIS 3.4 & 3.5)
1. **GCS Storage:** 365-day custom time deletion for evidence, 30-day age deletion for quarantine, 7-day soft-delete grace window ([`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf)).
2. **Cloud SQL Backups:** Daily automated backups with 30-day retention count and 7-day Point-in-Time Recovery ([`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf)).
3. **Application Purge Routine:** Stored procedure (`dbo.sp_Appraiso_Data_Disposal_Routine`) for cascade purge of appraisals > 6 years and PII anonymization ([`scripts/sp_Appraiso_Data_Disposal_Routine.sql`](file:///d:/appraiso-demo/scripts/sp_Appraiso_Data_Disposal_Routine.sql)).

### B. Sensitive Data Access Logging (CIS 3.14)
* In [`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf):
  * Cloud Audit **Data Access Logs** enabled for `storage.googleapis.com` and `secretmanager.googleapis.com`.
  * Captures `DATA_READ`, `DATA_WRITE`, and `ADMIN_READ` events.
  * **Zero Secret Logging:** Secret Manager APIs log caller metadata only; cleartext secret payloads are never logged.
  * **Continuous DLP Profiling:** GCS log archive export sink continuously routes compliance logs to GCS, where Google Sensitive Data Protection (DLP) profiles them monthly for PII leakage.

---

## 6. The End-User Device Scope Clarification

Because the literal title of CIS 3.6 is *"Encrypt Data on End-User Devices"*, the following governance boundaries are documented for auditors:

### 1. Cloud Infrastructure vs. Endpoint Boundary
* Cloud Storage and Cloud SQL are cloud-hosted managed backend infrastructure, **not end-user client devices**.
* No production database or storage volumes run on developer or dealership workstations.

### 2. Dealership & Mobile Inspection Devices (MSXI MDM Governance)
* Dealership tablets, mobile appraisal smartphones, and auditor laptops accessing Appraiso are governed by **MSXI Enterprise Mobile Device Management (MDM / Microsoft Intune)**.
* **Full-Disk Encryption:** All corporate endpoints enforce **BitLocker (Windows) or FileVault (macOS) with XTS-AES 256 encryption**.

### 3. Web Application In-Memory Upload Architecture
* When a dealership user uploads vehicle inspection photos via the web application:
  * The browser uses **HTML5 in-memory File API streaming** directly to GCS via a V4 Signed URL.
  * Photos are transmitted directly from device RAM to Cloud Storage over TLS 1.3.
  * **Zero Local Cache:** The web application creates **no persistent, unencrypted local file cache** on the mobile device's disk.

---

## 7. Compliance Verification Checklist & Artifact Locations

| CIS 3.6 Component | Verification Method | Source Code Location | Proof Artifact Location |
| :--- | :--- | :--- | :--- |
| **Approval** | Approved Taxonomy & Matrix | [`MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx`](file:///d:/appraiso-demo/MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx) | [`CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv) |
| **Inventory** | 4 Stores & 5 Data Flows | [`docs/CIS_3_TECHNICAL_DATA_INVENTORY.md`](file:///d:/appraiso-demo/docs/CIS_3_TECHNICAL_DATA_INVENTORY.md) | [`CIS3Files/Appraiso_Realtime_Secrets_and_Logs_Matrix.xlsx`](file:///d:/appraiso-demo/CIS3Files/Appraiso_Realtime_Secrets_and_Logs_Matrix.xlsx) |
| **IAM Least Privilege** | Zero Admin, Dedicated SA | [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf) (Lines 100–126) | [`CIS3Files/ITEM_2_RUNTIME_IAM_PROOF.txt`](file:///d:/appraiso-demo/CIS3Files/ITEM_2_RUNTIME_IAM_PROOF.txt) |
| **Private Paths** | VPC Peering, No Public IP | [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf) (Lines 20–29) | [`CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt) |
| **TLS 1.2+** | Enforced SSL Mode | [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf) (Line 27) | `ssl_mode = "ENCRYPTED_ONLY"` |
| **GCS PAP & UBLA** | Enforced PAP, True UBLA | [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf) (Lines 12–13, 66–67) | [`CIS3Files/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md`](file:///d:/appraiso-demo/CIS3Files/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md) |
| **Negative Access** | 0 Public Principals | [`scripts/verify_cis_secrets_and_logs.py`](file:///d:/appraiso-demo/scripts/verify_cis_secrets_and_logs.py) | 0 `allUsers` verified across all buckets & secrets |
| **Retention/Disposal** | Lifecycles & Stored Proc | [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf)<br>[`scripts/sp_Appraiso_Data_Disposal_Routine.sql`](file:///d:/appraiso-demo/scripts/sp_Appraiso_Data_Disposal_Routine.sql) | [`docs/CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.md`](file:///d:/appraiso-demo/docs/CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.md) |
| **Access Logging** | Data Access Audit Config | [`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf) (Lines 50–79) | Storage & Secret Manager `DATA_READ`/`DATA_WRITE` active |
| **Endpoint MDM** | Intune BitLocker XTS-AES | MSXI Enterprise Policy | Mobile in-memory streaming; zero local disk caching |
