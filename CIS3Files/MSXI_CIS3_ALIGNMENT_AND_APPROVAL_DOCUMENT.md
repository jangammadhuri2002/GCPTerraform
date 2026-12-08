# Appraiso — CIS Control 3 (Data Protection: 3.1 – 3.14)
## MSXI Alignment, Implementation Summary & Approval Document

---

### Welcome & Purpose of This Document

We have prepared this document to walk you through **CIS Control 3 (Data Protection — Safeguards 3.1 to 3.14)** for the **Appraiso** platform. Here, we explain **what we are achieving**, **what we are doing** across every data source, and **where your consent and approval are required**.

Wherever you see a **🔴 [MSXI ACTION / APPROVAL REQUIRED]** mark, we need your team's confirmation, decision, or input. Please review those highlighted items and share your feedback so we can finalize the right solution together.

---

## Quick Overview: How We Handle Each Data Source Across CIS 3

Before going one by one, here is a simple view of how Appraiso handles each data store, including where a control is **not applicable** and what **alternative** we use instead:

| Data Source | What Lives Here | How We Protect It | Retention / Backup Strategy |
| :--- | :--- | :--- | :--- |
| **1. Cloud Storage (GCS)** | Inspection photos/videos, quarantine uploads, signed PDF reports, OEM docs | Private buckets only (`UBLA = true`, `PAP = enforced`), TLS 1.3, AES-256, Cloud DLP monthly scan | • **Evidence:** 365 days (or 6 yrs if approved) + 7-day soft delete<br>• **Quarantine:** 30 days + 7-day soft delete<br>• **Reports:** 6 years (2,190 days) |
| **2. Cloud SQL (SQL Server)** | User PII, dealer info, appraisal records, AI findings, immutable audit log | Private VPC IP only (no public IP), `ENCRYPTED_ONLY` TLS, hardened DB flags, credentials in Secret Manager | • **Daily Backups:** 30 days<br>• **Point-in-Time Recovery (PITR):** 7 days<br>• **Appraisal Records:** 6 years (2,190 days) |
| **3. Qdrant Vector DB** | Mathematical AI damage embeddings (zero customer PII) | Private VPC subnet, port 6333 firewalled, encrypted disk (AES-256) | • Synced with parent appraisal (6 years); deleted via Qdrant API when appraisal expires |
| **4. Secret Manager** | 10 runtime secrets (DB password, API keys, JWT, Entra secret) | HSM AES-256 encryption, per-secret least-privilege IAM, 90-day rotation | • **DLP Not Applicable:** Scanning secrets would leak them. **Alternative:** Strict IAM + 90-day rotation + HSM encryption |
| **5. Cloud Logging** | Data Access audit logs (`DATA_READ`/`DATA_WRITE`) & app traces | In-app PII masking before logging + 365-day compliance log bucket | • **Operational Logs:** 30 days<br>• **Compliance Audit Logs:** 365 days (`_Required` admin logs = 400 days) |
| **6. End-User Devices** | Dealer phones/tablets & auditor laptops | Web app streams uploads from memory (zero local file cache on device) | • **Cloud N/A:** Managed by **MSXI Intune MDM** (BitLocker/FileVault + USB block) |

---

## Step-by-Step Breakdown: CIS 3.1 to 3.14

### CIS 3.1 — Establish and Maintain a Data Management Process
* **What we are doing:** Creating the official rulebook for all Appraiso data — defining who owns each dataset, how sensitive it is, where it lives (`us-central1`), how long we keep it, how we delete it, and which AI/cloud services can process it.
* **How we are achieving it:** We built the Data Management Matrix (`5_UNIFIED_CIS_3_1_MASTER_MATRIX.csv`) and the Bucket Governance Report (`CIS_3.1_DATA_MANAGEMENT_REPORT_BUCKETS.md`).

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.1]**
> * **Fill in Real Owner Names:** Please replace generic role titles (`MSXI Data Governance`, `MSXI Audit Operations`, `MSXI Compliance Officer`) with **real MSXI owner names, titles, and emails** on the sign-off block.
> * **Approve Data Residency (`us-central1`):** Please confirm `us-central1` (Iowa, USA) is approved for all markets, and confirm whether any EU dealer personal data is excluded from Vertex AI in `us-central1`.
> * **Approve Retention Baseline:** 6 years (2,190 days) is currently a **working assumption**. Please confirm your formal approval.

---

### CIS 3.2 — Establish and Maintain a Data Inventory
* **What we are doing:** Keeping an up-to-date catalog of every place Appraiso stores sensitive data (GCS buckets, 13 Cloud SQL tables, Qdrant collections, 10 secrets, and 13 log streams).
* **How we are achieving it:** We documented all data stores in `CIS_3_DATA_STORES_INVENTORY.csv` and enabled Google Cloud Sensitive Data Protection (Cloud DLP) discovery profiling on GCS buckets to automatically detect PII.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.2]**
> * **Reconcile Live Inventory:** Please provide **read-only GCP access** (or an export of live buckets/tables) on NPD, QA, and PROD if you want us to reconcile any existing legacy buckets against this inventory.

---

### CIS 3.3 — Configure Data Access Control Lists (Least Privilege)
* **What we are doing:** Making sure only the exact service or person that needs data can access it — zero public access, zero shared admin accounts.
* **How we are achieving it:**
  * **GCS Buckets:** Enforced `Uniform Bucket-Level Access = true` and `Public Access Prevention = enforced`. Created a dedicated runtime service account (`appraiso-backend`) with object-only permissions.
  * **Cloud SQL:** Disabled Public IP (`ipv4_enabled = false`), locked to Private VPC only, and stored DB credentials in Secret Manager.
  * **Secret Manager:** Granted `roles/secretmanager.secretAccessor` strictly per secret.
  * **Application Layer:** Preserving RBAC/ownership checks so Dealer A can never view Dealer B's data.

> 🟢 **Best Practice Applied:** We are enforcing `UBLA = true`, `PAP = enforced`, and Private IP by default on all new resources. **Is this fine with your team?**

---

### CIS 3.4 — Enforce Data Retention
* **What we are doing:** Automatically deleting or archiving data when its approved lifetime ends, while keeping safe recovery backups.
* **How we are achieving it:**
  * **GCS Buckets:** Evidence bucket deletes after **365 days** (or 6 years if approved); Quarantine bucket deletes after **30 days**; **7-day soft-delete** recovery window on all buckets.
  * **Cloud SQL Backups & PITR:** Maintaining **30 days of automated daily backups** and **7 days of Point-in-Time Recovery (PITR)**.
  * **Database Records:** Built `sp_Appraiso_Data_Disposal_Routine.sql` to purge completed appraisals after **6 years (2,190 days)** — currently held in `@DryRun = 1` mode.
  * **Audit Logs:** Dedicated compliance log bucket set to **365 days** retention (`locked = false` by default).

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.4]**
> * **Backups & PITR Consent:** We are implementing **30-day automated backups** and **7-day PITR** for Cloud SQL, plus **7-day soft-delete** on GCS. **Is this fine for you, or do you want us to adjust or remove any of these?**
> * **Evidence Retention:** Confirm **365 days vs. 6 years** for evidence media, and **90 days** for abandoned/incomplete videos.
> * **Bucket Lock (Irreversible):** `lock_audit_log_retention` is currently `false` (unlocked) because locking cannot be undone. **Please consent if you want it locked in PROD, or keep it unlocked.**
> * **6-Year Purge Activation:** Please give written approval before we schedule the 6-year SQL disposal job.

---

### CIS 3.5 — Securely Dispose of Data
* **What we are doing:** Ensuring expired data or GDPR deletion requests are permanently erased and cannot be recovered.
* **How we are achieving it:**
  * **GCS:** Automated lifecycle deletion + 7-day soft-delete expiration (Google Cloud wipes physical blocks).
  * **Cloud SQL:** `sp_Appraiso_Data_Disposal_Routine.sql` cascade-deletes expired appraisals and anonymizes terminated user PII using **SHA-256 hashing**.
  * **Qdrant:** Deletes vector points via Qdrant REST API when the parent appraisal expires.
  * **Crypto-Shredding Alternative:** Since we use Google-Managed Encryption Keys (GMEK), we rely on storage/row deletion rather than key destruction.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.5]**
> * **GDPR Anonymization:** Please confirm that **SHA-256 anonymization** of terminated users is approved by MSXI Legal/Privacy (vs. immediate hard row deletion).

---

### CIS 3.6 — Encrypt Data on End-User Devices
* **What we are doing:** Ensuring dealer phones/tablets and auditor laptops do not store unencrypted Appraiso data locally.
* **How we are achieving it:**
  * **Appraiso Web App:** Streams inspection photos/videos **directly from browser memory** to GCS using V4 Pre-Signed URLs — **zero unencrypted local file cache** is created on the device.
  * **Not Applicable to Cloud Infrastructure:** GCS and Cloud SQL are cloud servers, not end-user devices. **Alternative:** Corporate laptops/tablets are governed by MSXI Enterprise MDM.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.6]**
> * **MDM Attestation:** Please confirm that auditor/admin laptops and corporate devices are managed by **MSXI Microsoft Intune MDM** with **BitLocker / FileVault** full-disk encryption enabled.

---

### CIS 3.7 — Establish and Maintain a Data Classification Scheme
* **What we are doing:** Grouping all Appraiso data into 4 sensitivity tiers (**Public, Internal, Confidential, Restricted**) and attaching security rules and Terraform labels to each.
* **How we are achieving it:** Mapped all data categories (`DC-01` to `DC-22`) to the MSXI 4-tier taxonomy and stamped `data_class` and `category_id` labels onto GCS, Cloud SQL, and Secret Manager in Terraform.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.7]**
> * **Approve Classification Register:** Please review and sign off on `MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx` and confirm the tier assignments.

---

### CIS 3.8 — Document Data Flows
* **What we are doing:** Mapping every path where data enters, moves through, or leaves Appraiso.
* **How we are achieving it:** Documented **30 target-state data flows (`F01`–`F30`)** across NPD, QA, and PROD in `CIS_3_DATA_FLOWS_INVENTORY.csv` and `Appraiso_Data_Flows_CIS_3.8.pptx`.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.8]**
> * **LevelBlue Sensor Egress (`F26`):** Confirm how the LevelBlue SIEM sensor egresses logs (Cloud NAT vs. proxy).
> * **Qdrant Disk Encryption (`F13`):** Confirm whether Customer-Supplied Encryption Keys (CSEK) are required for Qdrant VM disks.
> * **Entra ID SSO (`F04` / `F05`):** Provide Entra ID App Registration details for auditor login.

---

### CIS 3.9 — Encrypt Data on Removable Media
* **What we are doing:** Protecting data on USB drives or external media.
* **How we are achieving it:** **Not Applicable to Cloud Infrastructure** — Google Cloud data centers prohibit physical removable media, and direct DB/GCS exports to USB are disabled. **Alternative:** Controlled via MSXI corporate USB policy.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.9]**
> * **USB Policy Confirmation:** Please confirm MSXI corporate MDM blocks/encrypts USB mass storage on employee laptops.

---

### CIS 3.10 — Encrypt Sensitive Data in Transit
* **What we are doing:** Locking all data while it travels over the network.
* **How we are achieving it:** Enforced **HTTPS / TLS 1.2+ & TLS 1.3** across all public endpoints (GCS, Load Balancer, Entra ID, Mailgun) and `ssl_mode = "ENCRYPTED_ONLY"` on Cloud SQL over Private VPC. Plaintext HTTP (port 80) is rejected.
* **Qdrant Note:** Traffic stays inside the Private VPC; if Qdrant internal TLS is not enabled on the VM, private-network firewalling + API key act as compensating controls.

> 🟢 **Best Practice Applied:** `ENCRYPTED_ONLY` and TLS 1.2+/1.3 are enforced by default. **Is this fine with your team?**

---

### CIS 3.11 — Encrypt Sensitive Data at Rest
* **What we are doing:** Locking all stored data on disks, buckets, backups, and vaults with **AES-256**.
* **How we are achieving it:** Using **Google-Managed Encryption Keys (GMEK, AES-256)** across GCS, Cloud SQL, backups, Secret Manager (HSM), Logging, and Qdrant disks. We also have a ready-to-deploy **CMEK (Cloud KMS)** Terraform blueprint if needed.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.11]**
> * **GMEK vs. CMEK in PROD:** Please confirm if **GMEK (AES-256)** is approved for PROD, or if MSXI requires **CMEK (Cloud KMS)** (and who will own key management/rotation).

---

### CIS 3.12 — Segment Data Processing and Storage Based on Sensitivity
* **What we are doing:** Separating untrusted uploads, PII, AI math vectors, and audit logs so a compromise in one area doesn't expose another.
* **How we are achieving it:**
  * **GCS:** Separate `quarantine` bucket (`DC-12`) vs. `evidence` bucket (`DC-01`).
  * **Cloud SQL:** Isolated in Private VPC, with logical separation between PII (`DealerUsers`), appraisals (`AppraisalJobs`), and immutable audit logs (`AppraisoAuditEvents`).
  * **Qdrant:** Stores **only numerical vectors + damage labels** (zero customer PII).
  * **Secret Manager:** 10 separate secrets instead of one shared secret.

> 🟢 **Best Practice Applied:** Physical bucket separation, Private VPC isolation, and PII-free Qdrant vectors are applied by default.

---

### CIS 3.13 — Deploy a Data Loss Prevention (DLP) Solution
* **What we are doing:** Automatically scanning for misplaced PII (emails, names, phones, addresses, driver's licenses, SSNs, credit cards, VINs).
* **How we are achieving it:**
  * **GCS Buckets:** Monthly Cloud DLP discovery profiling (`appraiso-gcs-profiling`) across 8 `infoTypes`.
  * **Secret Manager (Not Applicable):** Scanning decrypted secrets would expose them in logs. **Alternative:** HSM encryption + strict per-secret IAM + 90-day rotation.
  * **Qdrant (Not Applicable):** Stores float arrays, not text. **Alternative:** PII is stripped before vectorization.
  * **Cloud Logging:** Two-tier defense — app middleware masks PII before logging, and exported log archives in GCS are scanned monthly by DLP.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.13]**
> * **Video DLP Choice:** Native Cloud DLP does not scan video files. Please confirm whether we should build the FFmpeg frame-extraction pipeline, use Video Intelligence API, or sign a **formal CIS 3.13 exception** for video.
> * **DLP Alert Owner:** Please provide the **email/ticket queue** where Cloud DLP findings should be sent.

---

### CIS 3.14 — Log Sensitive Data Access
* **What we are doing:** Recording who read, changed, or deleted sensitive data (and distinguishing AI suggestions from human overrides) without ever logging passwords or raw photos.
* **How we are achieving it:**
  * **Layer 1 (GCP Infrastructure):** Enabled `DATA_READ`, `DATA_WRITE`, and `ADMIN_READ` Cloud Audit Logs for GCS, Secret Manager, and Cloud SQL, routed to a 365-day compliance log bucket.
  * **Layer 2 (Application Database):** Built `dbo.AppraisoAuditEvents` with an anti-tampering trigger (`TR_AppraisoAuditEvents_PreventTampering`) blocking `UPDATE`/`DELETE`.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 3.14]**
> * **Audit Log Volume & Cost:** Please confirm `DATA_READ` and `DATA_WRITE` logging across Cloud SQL, Storage, and Secret Manager is approved for your log ingestion budget.

---

## Detailed Summary Matrix (What We Are Achieving & Where MSXI Consent Is Needed)

| CIS | Safeguard | How We Achieve It | Default Strategy / Numbers | MSXI Consent / Action Needed |
| :---: | :--- | :--- | :--- | :--- |
| **3.1** | Data Management Process | Master Matrix + Bucket Report | `us-central1`, 6-yr working assumption | 🔴 **Approve** retention, residency & fill in **real owner names** |
| **3.2** | Data Inventory | Data Stores CSV + Cloud DLP | All buckets, 13 SQL tables, Qdrant, 10 secrets, 13 logs | 🔴 **Provide** read-only GCP access (if reconciling existing env) |
| **3.3** | Access Control | UBLA, PAP, Private IP, Per-Secret IAM | Zero public access, dedicated runtime SA | 🟢 **Confirm** default least-privilege setup is fine |
| **3.4** | Data Retention | GCS Lifecycle + SQL Backups + Stored Proc | **30d** SQL backups, **7d PITR**, **365d** evidence, **30d** quarantine, **7d** soft-delete, **365d** audit logs (unlocked) | 🔴 **Consent** to backup/PITR/retention numbers, **Bucket Lock** (`false` vs `true`), and **6-yr purge** |
| **3.5** | Secure Disposal | GCS delete + SQL purge + SHA-256 + Qdrant API | Storage/row erasure (no key destruction under GMEK) | 🔴 **Approve** SHA-256 user anonymization vs. hard delete |
| **3.6** | End-User Devices | In-memory browser upload (zero local cache) | Cloud N/A — **Alternative:** MSXI Intune MDM | 🔴 **Confirm** Intune BitLocker/FileVault on corporate devices |
| **3.7** | Data Classification | 4-Tier Taxonomy + Terraform Labels | Public, Internal, Confidential, Restricted | 🔴 **Sign off** on Classification Register v1.2 |
| **3.8** | Data Flows | 30 Target-State Flows (`F01`–`F30`) | 18 Decided, 12 Open (3 MSXI-owned) | 🔴 **Confirm** LevelBlue egress (`F26`), Qdrant CSEK (`F13`), Entra ID (`F04`/`F05`) |
| **3.9** | Removable Media | Cloud N/A (no USB in GCP) | **Alternative:** MSXI corporate USB policy | 🔴 **Confirm** USB mass-storage block on laptops |
| **3.10** | Encryption in Transit | TLS 1.2+/1.3 + SQL `ENCRYPTED_ONLY` | Port 80 HTTP rejected; Private VPC for SQL/Qdrant | 🟢 **Confirm** default TLS & Private VPC compensating controls |
| **3.11** | Encryption at Rest | AES-256 (GMEK default, CMEK-ready) | GMEK across all stores | 🔴 **Confirm** GMEK for PROD or mandate CMEK (Cloud KMS) |
| **3.12** | Data Segmentation | Separate buckets, Private VPC, PII-free Qdrant | Quarantine vs. Evidence; zero PII in vectors | 🟢 **Confirm** segmentation design is fine |
| **3.13** | DLP Solution | Cloud DLP on GCS (8 infoTypes) + app log masking | Secrets & Qdrant N/A — **Alternative:** IAM/90d rotation & PII stripping | 🔴 **Decide** Video DLP option/exception & provide **DLP alert owner** |
| **3.14** | Audit Logging | Cloud Audit `DATA_READ`/`DATA_WRITE` + SQL Ledger | 365-day log bucket + tamper-proof SQL table | 🔴 **Approve** Data Access log volume/cost |

---

### Formal Sign-Off Block (For MSXI Completion)

| Role | Name & Email | Title | Date | Approval Status |
| :--- | :--- | :--- | :--- | :--- |
| **MSXI Data Governance / Owner** | *[Please Fill In]* | *[Title]* | *[Date]* | *[Approved / Changes Requested]* |
| **MSXI InfoSec / Compliance** | *[Please Fill In]* | *[Title]* | *[Date]* | *[Approved / Changes Requested]* |
| **Appraiso Technical Lead** | Miracle / Appraiso Engineering | Lead Cloud Engineer | 2026-12-02 | Ready for MSXI Review |
