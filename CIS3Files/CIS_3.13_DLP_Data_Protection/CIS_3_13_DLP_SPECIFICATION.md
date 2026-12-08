# CIS Controls v8.1 — Safeguard 3.13: Data Loss Prevention (DLP) Specification
## Deploy an Automated Data Loss Prevention Solution

---

### Document Control
- **Document ID:** APPRAISO-CIS-3.13-DLP-SPEC-v1.0
- **Safeguard Reference:** CIS Controls v8.1 Safeguard 3.13 (Implementation Group 2 & 3)
- **Classification:** MSXI Confidential / Regulatory Compliance Document
- **Primary Systems:** Google Cloud Sensitive Data Protection (Cloud DLP / SDP), Google Cloud Storage (GCS), Cloud SQL (Microsoft SQL Server), Google Secret Manager, Qdrant Vector Database, Cloud Run Ephemeral Microservices, Google Cloud Logging, Vertex AI (Gemini 1.5)
- **Environments Covered:** `DEV` (`newaiproject-510015`), `NPD` (`smart-audit-engine-npd`), `QA` (`smart-audit-engine-qa`), `PROD` (`smart-audit-engine-prd`)
- **Author:** MSXI / Appraiso DevSecOps & Architecture Engineering Team
- **Effective Date:** November 2026

---

## 1. Executive Summary & Objective

CIS Controls v8.1 Safeguard 3.13 establishes:
> *"Deploy an automated Data Loss Prevention (DLP) solution to identify all sensitive data stored, processed, or transmitted the enterprise is responsible for, and to detect and prevent unauthorized exfiltration and exposure."*

While encryption in transit (CIS 3.10), encryption at rest (CIS 3.11), and data segmentation (CIS 3.12) enforce boundaries around known sensitive data stores, **DLP provides the automated safety net** to detect when sensitive data inadvertently drifts, leaks, or gets stored in unauthorized locations.

For the Appraiso platform, DLP is implemented using a **defense-in-depth model**:
1. **Automated At-Rest Profiling:** Native Google Cloud Sensitive Data Protection (SDP / Cloud DLP) continuously crawls and profiles Cloud Storage buckets and database schemas for automotive and personal PII.
2. **Preventative In-Transit Sanitization:** Containerized application logging middleware masks and redacts secrets, tokens, and PII at the source before emission to log streams.
3. **Architectural Exclusion:** Cryptographic vaults (Secret Manager) and mathematical vector stores (Qdrant) enforce preventative isolation where active DLP scanning represents an anti-pattern or security hazard.

---

## 2. How Cloud DLP Recognizes Sensitive Data (Detection Mechanics)

Auditors and security teams frequently ask: *How can Cloud DLP distinguish an actual credit card number or phone number from arbitrary numbers in a database or image?*

Google Cloud Sensitive Data Protection utilizes a 4-tier inspection pipeline:

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                        CLOUD DLP 4-TIER DETECTION PIPELINE                             │
│                                                                                        │
│  [ Raw Data Input: GCS File / Image OCR / SQL Cell ]                                   │
│                         │                                                              │
│                         ▼                                                              │
│  STEP 1: PATTERN & REGEX MATCHING                                                      │
│  • Matches structural formatting (e.g. \d{3}-\d{2}-\d{4} for SSN)                      │
│                         │                                                              │
│                         ▼                                                              │
│  STEP 2: MATHEMATICAL CHECKSUM VALIDATION                                              │
│  • Credit Cards: Luhn Algorithm (Mod-10 Checksum) + IIN/BIN Prefix Validation          │
│  • VIN: Mod-11 Check Digit (Pos 9) + Alphanumeric Weight Matrix (excludes I, O, Q)    │
│  • SSN: Area number exclusion (no 000, 666, 900-999)                                  │
│                         │                                                              │
│                         ▼                                                              │
│  STEP 3: CONTEXTUAL TOKEN PROXIMITY                                                    │
│  • Analyzes surrounding words within proximity window (-/+ 50 chars)                   │
│  • Presence of "Phone", "Mobile", "Card", "Exp", "VIN", "Customer"                    │
│  • Escalates confidence likelihood from 'POSSIBLE' to 'LIKELY' / 'VERY_LIKELY'         │
│                         │                                                              │
│                         ▼                                                              │
│  STEP 4: MACHINE LEARNING & DICTIONARY LOOKUP                                          │
│  • Named Entity Recognition (NER) for PERSON_NAME                                      │
│  • Postal & Geospatial Gazetteers for STREET_ADDRESS                                   │
│                         │                                                              │
│                         ▼                                                              │
│  [ Output: Validated Finding with Severity, Confidence Score & Risk Profile ]          │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

### 2.1 Inspection Mechanics by Data Type

| infoType Name | Primary Pattern | Mathematical Checksum / Rule | Contextual Clues |
| :--- | :--- | :--- | :--- |
| **`CREDIT_CARD_NUMBER`** | 13–19 digit numeric sequence | **Luhn Algorithm (Mod 10 Checksum)** validates mathematical card integrity. Verifies Major Industry Identifier (Visa: `4`, Mastercard: `51-55`, Amex: `34/37`). Discards arbitrary 16-digit strings. | `card`, `credit`, `exp`, `cvv`, `visa`, `mastercard`, `amex`, `billing` |
| **`VEHICLE_IDENTIFICATION_NUMBER`** | 17 alphanumeric characters | **Mod 11 Check Digit Validation** calculated at character position 9 using ISO 3779 weight matrix. Strict exclusion of confusing characters (`I`, `O`, `Q`). | `vin`, `vehicle`, `chassis`, `make`, `model`, `odometer`, `appraisal` |
| **`PHONE_NUMBER`** | ITU E.164 and North American Numbering Plan (NANP) patterns | Area code and exchange code validation (area codes cannot begin with 0 or 1; exchanges cannot be `555` except reserved blocks). | `phone`, `tel`, `mobile`, `cell`, `fax`, `call`, `contact` |
| **`US_SOCIAL_SECURITY_NUMBER`** | `\d{3}-\d{2}-\d{4}` or 9 contiguous digits | Area number cannot be `000`, `666`, or `900-999`. Group number cannot be `00`. Serial number cannot be `0000`. | `ssn`, `social security`, `tax id`, `tin`, `ss#` |
| **`US_DRIVERS_LICENSE_NUMBER`** | State-specific alphanumeric regexes (e.g., California: 1 letter + 7 digits) | State jurisdiction matching and checksum algorithms where published by DMV authorities. | `dl`, `license`, `driver`, `dmv`, `operator`, `state id` |
| **`EMAIL_ADDRESS`** | RFC 5322 compliant email regex (`local@domain.tld`) | Top-level domain (TLD) existence verification and character boundary checks. | `email`, `e-mail`, `mail`, `contact`, `to:`, `from:` |
| **`PERSON_NAME`** | Capitalized token sequences | Pre-trained Named Entity Recognition (NER) ML models combined with global census frequency dictionaries. | `mr`, `mrs`, `ms`, `dr`, `name`, `customer`, `dealer`, `appraiser` |
| **`STREET_ADDRESS`** | Numeric building number followed by street name and suffix | Postal dictionaries matching common suffixes (`St`, `Ave`, `Blvd`, `Rd`, `Lane`, `Way`, `Suite`, `Apt`). | `address`, `city`, `state`, `zip`, `residence`, `location` |

### 2.2 How It Operates Across Storage Types
- **Unstructured Files & Photos in GCS:**
  - Text, CSV, JSON: Streamed and tokenized directly.
  - Inspection Photos / Vehicle Images (JPEG, PNG): Cloud DLP executes in-memory **Optical Character Recognition (OCR)** to extract visible text from vehicle window stickers, repair invoices, and registration cards before applying infoType rules.
- **Structured Relational Tables in Cloud SQL:**
  - Samples column data cells, cross-referencing column names (`user_email`, `phone_number`, `vin`) as strong contextual tokens.
  - Generates table-level sensitivity scores (`HIGH`, `MEDIUM`, `LOW`) and predicted infoTypes.

---

## 3. Resource-by-Resource DLP Governance

### 3.1 Google Cloud Storage (GCS)
- **Implementation:** Declared in `infra/dlp.tf` via `google_data_loss_prevention_inspect_template.appraiso_pii_template` and `google_data_loss_prevention_discovery_config.appraiso_gcs_profiling`.
- **Target Buckets:** `${var.project_id}-appraiso-evidence-${var.environment}` and `${var.project_id}-appraiso-quarantine-${var.environment}`.
- **Cadence:** Automated monthly discovery profiling (`UPDATE_FREQUENCY_MONTHLY`).
- **Permissions:** Google DLP Service Agent (`service-[PROJECT_NUM]@dlp-api.iam.gserviceaccount.com`) is granted `roles/storage.objectViewer`.
- **Verified Status:** Profile active in `us-central1` with baseline evidence recorded in `CIS_3.2_SDP_PROFILING_EVIDENCE.csv`.

### 3.2 Cloud SQL for Microsoft SQL Server
- **Implementation:** Column-level classification mapped in `CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv`.
- **Target Tables:** `dbo.DealerUsers` (User PII), `dbo.Dealers` (Dealer Contact PII), `dbo.AuditorStaff` (Employee PII), `dbo.AppraisalJobs` (VIN / Transaction records).
- **Cadence:** Discovery profiling bound to database instance upon production deployment. (Live SQL instance spin-up deferred in DEV to eliminate licensing costs).

### 3.3 Google Secret Manager (Security Exclusion)
- **Role:** Cryptographic credentials and access tokens (`DC-08`).
- **Determination:** **EXCLUDED BY SECURITY DESIGN (Anti-Pattern).**
- **Rationale:**
  1. Decrypting secrets to pass cleartext keys through a regex scanner violates CIS Safeguard 3.14 ("Do not log secrets").
  2. High-entropy cryptographic strings generate 100% false positive noise.
  3. Google Cloud DLP does not offer a Secret Manager scanning target by design.
- **Compensating Controls:** Automated 90-day rotation (`rotation_period = "7776000s"` in `infra/secrets.tf`), AES-256 envelope encryption, and per-secret least-privilege IAM.

### 3.4 Qdrant Vector Database
- **Role:** High-dimensional mathematical embeddings for vehicle damage similarity searches (`DC-05`).
- **Determination:** **PREVENTATIVE GATEWAY EXCLUSION.**
- **Rationale:** 768-dimensional float vectors cannot be parsed by text-based DLP scanners.
- **Compensating Controls:** Ingestion pipelines sanitize and exclude all customer PII (VIN, name, email) prior to generating embeddings. Qdrant holds only anonymous damage labels (`front_bumper`, `scratch`, `severity: 0.85`), preventing PII exfiltration even during a full database compromise.

### 3.5 Google Cloud Logging & Telemetry
- **Implementation:** Two-tier defense:
  - **Tier 1 (Proactive Prevention at Source):** Application container logging middleware (Winston / Morgan regex sanitizer) redacts authorization headers, session tokens, passwords, and personal identifiers before emitting log lines to stdout.
  - **Tier 2 (Asynchronous Detection at Rest):** Compliance audit logs exported to Cloud Storage are included in the monthly SDP profiling sweep.

### 3.6 Vertex AI / Gemini 1.5 Pro Boundary
- **Implementation:** Pre-inference image sanitization removes EXIF GPS coordinates and metadata tags before submitting media to Gemini 1.5. Google Cloud Enterprise terms guarantee customer prompts are not retained or used for public foundation model retraining.

### 3.7 End-User Mobile Devices & Dealer Web
- **Implementation:** Mobile appraisal photos stream directly into GCS via V4 Pre-Signed memory streams without persisting unencrypted cached files on local dealer filesystems.

---

## 4. Master DLP Information Types (`infoTypes`)

The Appraiso inspection template (`appraiso-pii-inspection-template-${var.environment}`) enforces 8 core infoTypes:

| # | infoType Identifier | Data Category | Sensitivity Tier | Appraiso Context |
| :-: | :--- | :--- | :--- | :--- |
| **1** | `EMAIL_ADDRESS` | `DC-02` | Confidential | Appraiser, dealer contact, and system user emails. |
| **2** | `PERSON_NAME` | `DC-02` | Confidential | Vehicle owners, appraisal inspectors, dealership managers. |
| **3** | `PHONE_NUMBER` | `DC-02` | Confidential | Dealer contact phone, customer callback numbers. |
| **4** | `STREET_ADDRESS` | `DC-03` | Confidential | Dealership physical street address and billing locations. |
| **5** | `US_DRIVERS_LICENSE_NUMBER` | `DC-02` | Restricted | Government ID occasionally present on vehicle registration paperwork. |
| **6** | `US_SOCIAL_SECURITY_NUMBER` | `DC-02` | Restricted | Government ID strictly forbidden in appraisal evidence. |
| **7** | `CREDIT_CARD_NUMBER` | `DC-02` | Restricted | Payment card data strictly forbidden in appraisal evidence. |
| **8** | `VEHICLE_IDENTIFICATION_NUMBER`| `DC-04` | Confidential | 17-character automotive VIN used in vehicle appraisal and history lookup. |

---

## 5. Verification & Auditor Proof Procedure

Compliance with CIS Controls v8.1 Safeguard 3.13 is continuously verified via automated tooling:
1. **Automated Verification:**
   ```bash
   python scripts/verify_cis_3_13_dlp.py
   ```
2. **Cloud Discovery Engine:**
   ```bash
   python scripts/fetch_cis_3_13_dlp.py --project-id smart-audit-engine-npd
   ```
3. **Auditor Proof Files:**
   - Markdown: `CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_PROOF.md`
   - JSON: `CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_PROOF.json`
   - Master Matrix: `CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_MATRIX.csv`

---
*MSXI Appraiso DevSecOps — Ensuring Uncompromising Data Loss Prevention and CIS Controls v8.1 Compliance.*
