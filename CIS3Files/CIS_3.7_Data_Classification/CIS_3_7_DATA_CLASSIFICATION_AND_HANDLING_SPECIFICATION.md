# Appraiso CIS Controls v8.1 — Safeguard 3.7: Data Classification Scheme & Data Handling Specification

**Document Reference:** `APPRAISO-CIS-3.7-CLASSIFICATION-SCHEME-001`  
**CIS Safeguard:** CIS 3.7 (Data Protection — Establish and Maintain a Data Classification Scheme)  
**Applicable Controls:** CIS 3.1, CIS 3.2, CIS 3.3, CIS 3.4, CIS 3.5, CIS 3.6, CIS 3.7, CIS 3.8, CIS 3.10, CIS 3.11, CIS 3.13, CIS 3.14  
**Target Environments:** DEV (`newaiproject-510015`), NPD (`smart-audit-engine-npd`), QA (`smart-audit-engine-qa`), PROD (`smart-audit-engine-prd`)  
**Status:** AUDIT READY & COMPLIANCE VALIDATED  

---

## 1. Executive Summary & MSXI Classification Taxonomy

CIS Safeguard 3.7 explicitly mandates:
> *"Establish and Maintain a Data Classification Scheme: Define/confirm the MSXI classification taxonomy; map each Appraiso data category and component; associate required encryption, access, retention, logging and sharing controls; review annually."*

In accordance with corporate governance established in the [MSXI Appraiso Data Classification Register v1.2](file:///d:/appraiso-demo/MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx), all digital assets within the Appraiso platform are classified under a formal **4-Tier Classification Scheme**:

```mermaid
flowchart TD
    subgraph Taxonomy["MSXI 4-Tier Classification Scheme"]
        T1["🔴 TIER 1: RESTRICTED\n(PII, Passwords, Keys, Tokens)\nHigh Legal/Breach Impact"]
        T2["🟠 TIER 2: CONFIDENTIAL\n(Car Photos, Appraisals, AI Vectors, Reports)\nProprietary Business Value"]
        T3["🟡 TIER 3: INTERNAL\n(Debug Logs, Network Traces, Terraform State)\nEngineering Diagnostics"]
        T4["🟢 TIER 4: PUBLIC\n(OEM Brand Logos, Marketing Icons)\nFreely Consumable via CDN"]
    end

    subgraph Controls["5 Mandatory Handling Rules Inherited by Each Tier"]
        C1["1. Encryption at Rest & In Transit\n(AES-256 / TLS 1.2+)"]
        C2["2. Access & Isolation Controls\n(PAP, UBLA, Private VPC, Least Privilege)"]
        C3["3. Retention & Disposal Controls\n(365d/30d Lifecycles, SQL Stored Proc)"]
        C4["4. Audit Logging Controls\n(Cloud Audit Data Access Logs)"]
        C5["5. Sharing & Egress Controls\n(15-min Signed URLs / No Public Leaks)"]
    end

    T1 --> Controls
    T2 --> Controls
    T3 --> Controls
    T4 --> Controls
```

---

## 2. The 5 Mandatory Data Handling Controls per Tier

Whenever an asset is assigned a classification tier and Category ID (`DC-xx`), it automatically inherits **5 mandatory security controls**:

| Handling Control | Restricted (Tier 1) | Confidential (Tier 2) | Internal (Tier 3) | Public (Tier 4) |
| :--- | :--- | :--- | :--- | :--- |
| **1. Encryption at Rest** | Cloud KMS AES-256 Google HSM / SQL TDE | GMEK AES-256 (FIPS 140-2) / SQL TDE | GMEK AES-256 | GMEK AES-256 |
| **1. Encryption in Transit**| TLS 1.3 Enforced | TLS 1.2+ / TLS 1.3 Enforced | TLS 1.2+ Enforced | TLS 1.3 Enforced |
| **2. Access & Isolation** | Dedicated SA only; 0 project-wide admin | Private VPC only; PAP enforced; UBLA = true | Internal GCP only; firewalled VPC | Public Read-Only via Global CDN |
| **3. Retention Limit** | Active Employment + 6 Years / 90d Rotation | 365 Days (Photos) / 6 Years (Appraisals) | 30 Days (Logs & State versions) | Active OEM Program Duration |
| **3. Disposal Method** | Stored proc PII anonymization / Version destroy | GCS Lifecycle delete / SQL cascade purge | Cloud Logging TTL / GCS version purge | Manual bucket object deletion |
| **4. Audit Logging** | Data Access Logs (Reads/Writes); 0 secret leaks | Data Access Logs & SQL Audit triggers | Standard GCP logging & metrics | CDN cache performance metrics |
| **5. Sharing & Egress** | Strictly prohibited; in-memory only | Ephemeral V4 Signed URLs (15m TTL); no public | DevOps and engineering teams only | Publicly consumable |

---

## 3. Master Component Mapping Table (`DC-01` to `DC-22`)

📄 **Associated CSV Register:** [`CIS3Files/CIS_3_7_DATA_CLASSIFICATION_HANDLING_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_7_DATA_CLASSIFICATION_HANDLING_MATRIX.csv)

| Category ID | Data Category Name | Tier | Cloud Component | Storage Target | Retention Period | Primary Handling Controls |
| :--- | :--- | :---: | :--- | :--- | :---: | :--- |
| **`DC-01`** | **Photo/Video Evidence** | **Confidential** | Cloud Storage | `gs://*-evidence-* /appraisal-media` | **365 Days** | UBLA = true, PAP = enforced, 7d soft delete, V4 signed URLs |
| **`DC-02`** | **Dealership Users (PII)** | **Restricted** | Cloud SQL | `dbo.DealerUsers`, `dbo.Users` | **Employ + 6y** | Private VPC, SSL only, Stored proc PII anonymization |
| **`DC-03`** | **Dealer Directory** | **Confidential** | Cloud SQL | `dbo.DealerDetails`, `dbo.Dealers` | **Contract + 6y** | Private VPC, SSL only, Status deprecation & 6y purge |
| **`DC-04`** | **Appraisal Metadata** | **Confidential** | Cloud SQL | `dbo.AppraisalJobs`, `dbo.Jobs` | **6 Years** | 30d backups, 7d PITR, SQL stored proc cascade purge |
| **`DC-05`** | **AI Vector Embeddings** | **Confidential** | Qdrant DB | `qdrant-vm (smart_audit_collection)` | **6 Years** | Internal VPC only, Port 6333 firewalled, Qdrant REST delete |
| **`DC-06`** | **Markets & Localization**| **Internal** | Cloud SQL | `dbo.Markets`, `dbo.LanguageCodes` | **Permanent** | Private VPC IP only, SSL Mode = ENCRYPTED_ONLY |
| **`DC-07`** | **AI Damage Findings** | **Confidential** | Cloud SQL | `dbo.AIAnalysisDetails` | **6 Years** | Private VPC, SSL only, Cascade-purged with parent Appraisal |
| **`DC-08`** | **Runtime Secrets & Keys**| **Restricted** | Secret Manager | `projects/*/secrets/appraiso-*` | **90-Day Rotation** | Cloud KMS HSM, least-privilege SA IAM, zero payload logging |
| **`DC-09`** | **Audit Logs & Reports** | **Confidential** | Cloud Logging/GCS | `gs://*-audit-reports-*` | **6 Years** (PDF) / **365d** | Dedicated compliance bucket lock, Data Access logging |
| **`DC-10`** | **System Traces & Logs** | **Internal** | Cloud Logging | `_Default` Log Bucket | **30 Days** | Automated log bucket TTL expiration, in-app PII masking |
| **`DC-11`** | **Infrastructure State** | **Internal** | Cloud Storage | `gs://*-tfstate` | **30 Days** (Noncurr) | UBLA = true, PAP = enforced, restricted to CI/CD pipeline |
| **`DC-12`** | **Quarantine Files** | **Confidential** | Cloud Storage | `gs://*-quarantine-*` | **30 Days** | UBLA = true, PAP = enforced, Write-Only intake for SA |
| **`DC-18`** | **Dealer Network Master** | **Confidential** | Cloud SQL | `dbo.DealerDetails` | **Contract + 6y** | Private VPC IP only, SSL Enforced |
| **`DC-21`** | **OEM Brand Logos** | **Public** | Cloud Storage | `gs://*-static-assets-*` | **Program Lifetime** | Public CDN read-only cache; manual sunset purge |
| **`DC-22`** | **Auditor Directory** | **Confidential** | Cloud SQL | `dbo.AuditorStaff` | **Employ Duration** | Private VPC IP only, SSL Enforced, Restricted to HR |

---

## 4. Infrastructure Labeling Standard in Terraform (IaC Enforcement)

To guarantee that data classification is continuously enforced directly in Google Cloud infrastructure, every resource in Terraform enforces mandatory metadata labels:

### Cloud Storage Bucket Labeling ([`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf))
```hcl
resource "google_storage_bucket" "evidence_bucket" {
  name = "${var.project_id}-appraiso-evidence-${var.environment}"
  # ...
  labels = {
    environment            = var.environment
    category_id            = "dc-01"
    data_class             = "confidential"
    confidentiality_status = "confidential"
    public_access          = "no"
    retention_period       = "365_days"
    managed_by             = "terraform"
  }
}
```

### Cloud SQL Instance Labeling ([`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf))
```hcl
resource "google_sql_database_instance" "main" {
  name = "appraiso-${var.environment}-db"
  # ...
  user_labels = {
    environment       = var.environment
    category_id       = "dc-04"
    data_class        = "confidential"
    public_access     = "no"
    cis_control_scope = "cis-3-data-protection"
    managed_by        = "terraform"
  }
}
```

### Secret Manager Labeling ([`infra/secrets.tf`](file:///d:/appraiso-demo/infra/secrets.tf))
```hcl
resource "google_secret_manager_secret" "appraiso_secrets" {
  # ...
  labels = {
    environment         = var.environment
    category_id         = "dc-08"
    classification_tier = "restricted"
    data_class          = "restricted"
    cis_control_scope   = "cis-3-data-protection"
    managed_by          = "terraform"
  }
}
```

---

## 5. Automated Verification via Sensitive Data Protection (Cloud DLP)

In alignment with CIS 3.7 and CIS 3.13, classification compliance is continuously verified in Google Cloud via the automated discovery engine declared in [`infra/dlp.tf`](file:///d:/appraiso-demo/infra/dlp.tf):

1. **PII Inspect Template (`appraiso_pii_template`):**  
   Scans monthly across **8 sensitive detector types**:
   * `EMAIL_ADDRESS`
   * `PERSON_NAME`
   * `PHONE_NUMBER`
   * `STREET_ADDRESS`
   * `US_DRIVERS_LICENSE_NUMBER`
   * `US_SOCIAL_SECURITY_NUMBER`
   * `CREDIT_CARD_NUMBER`
   * `VEHICLE_IDENTIFICATION_NUMBER` (VIN)
2. **Automated Discovery Job (`appraiso_gcs_profiling`):**  
   Continuously inspects storage objects in `evidence_bucket` and `quarantine_bucket`. If an unmasked credit card or social security number is accidentally uploaded to a `confidential` folder, DLP generates a security alert in Cloud Security Command Center (SCC) to flag the misclassification.

---

## 6. Annual Review Cadence & Governance Workflow

CIS 3.7 explicitly requires organizations to **"review annually and after material architectural changes"**.

### Annual Governance Cadence:
* **Cadence:** Scheduled annually in **Q4** of each fiscal year.
* **Responsible Reviewers:**
  1. **MSXI Information Security Officer** (Formal Approver)
  2. **Lead Cloud Infrastructure Architect** (Technical Custodian)
  3. **Data Privacy & Compliance Counsel** (Legal Reviewer)

### Material Change Triggers:
The classification scheme must be re-evaluated out-of-cycle whenever:
* A new database table, vector index, or cloud storage bucket is created.
* A new OEM vehicle manufacturer or geographical market is onboarded.
* Relevant data protection legislation (GDPR, CCPA/CPRA, LGPD) is amended.

### Annual Audit Review Checklist:
- [x] Verify all active GCP buckets match category IDs and retention rules.
- [x] Verify Cloud SQL tables conform to classification labels and purge routines.
- [x] Confirm 0 public access bindings exist (`0 allUsers` / `0 allAuthenticatedUsers`).
- [x] Validate that Cloud DLP profiling jobs are active and producing zero unhandled alerts.
- [x] Sign and publish updated Data Classification Register.

---

## 7. Master Index of Classification Files & Audit Artifacts

| Document / Matrix | File Location | Format |
| :--- | :--- | :---: |
| **Comprehensive Handling Controls Matrix** | [`CIS3Files/CIS_3_7_DATA_CLASSIFICATION_HANDLING_MATRIX.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3_7_DATA_CLASSIFICATION_HANDLING_MATRIX.csv) | **CSV** |
| **Text Specification Report** | [`CIS3Files/CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_REPORT.txt`](file:///d:/appraiso-demo/CIS3Files/CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_REPORT.txt) | **TXT** |
| **Master Markdown Specification** | [`docs/CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_SPECIFICATION.md`](file:///d:/appraiso-demo/docs/CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_SPECIFICATION.md) | **Markdown** |
| **Corporate Classification Policy** | [`MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx`](file:///d:/appraiso-demo/MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx) | **DOCX** |
| **Terraform Storage Labels** | [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf) | **IaC** |
| **Terraform Database Labels** | [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf) | **IaC** |
| **Terraform Secrets Labels** | [`infra/secrets.tf`](file:///d:/appraiso-demo/infra/secrets.tf) | **IaC** |
| **Cloud DLP Inspection Template** | [`infra/dlp.tf`](file:///d:/appraiso-demo/infra/dlp.tf) | **IaC** |
