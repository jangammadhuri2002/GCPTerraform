# CIS Controls v8.1 - Control 3: Data Protection Evidence Repository

This repository organizes all compliance evidence, audit reports, technical specifications, and verification scripts for **CIS Control 3 (Data Protection)** for the **Appraiso / Smart Audit Engine** platform.

> [!NOTE]
> All infrastructure-as-code files (`infra/*.tf`) remain preserved in their original location (`infra/`) to guarantee Terraform state continuity.

📊 **Interactive Executive Dashboard:** Open [**`CIS_3_COMPLIANCE_STATUS_DASHBOARD.html`**](file:///d:/appraiso-demo/CIS3Files/CIS_3_COMPLIANCE_STATUS_DASHBOARD.html) in any web browser for an interactive visual summary with live search and filtering across all 14 safeguards.
🚀 **Target Infrastructure Implementation Plan:** Read [**`CIS_3_NEW_INFRASTRUCTURE_IMPLEMENTATION_PLAN.md`**](file:///d:/appraiso-demo/CIS3Files/CIS_3_NEW_INFRASTRUCTURE_IMPLEMENTATION_PLAN.md) for the end-to-end rollout guide covering Cloud SQL, GCS, PostgreSQL/Qdrant, Cloud Logging, and Secret Manager.

---

## Evidence Directory Structure

```text
d:\appraiso-demo\CIS3Files\
├── CIS_3.1_Data_Management_Process/
├── CIS_3.2_Data_Inventory/
├── CIS_3.3_Access_Control/
├── CIS_3.4_Data_Retention/
├── CIS_3.5_Data_Disposal/
├── CIS_3.6_Data_Management_Standard/
├── CIS_3.7_Data_Classification/
├── CIS_3.8_Data_Flows/
├── CIS_3.10_Encryption_In_Transit/
├── CIS_3.11_Encryption_At_Rest/
├── CIS_3.13_DLP_Data_Protection/
└── CIS_3.14_Audit_Logging/
```

---

## Safeguard Mappings & Evidence Catalog

### 1. [CIS_3.1_Data_Management_Process](file:///d:/appraiso-demo/CIS3Files/CIS_3.1_Data_Management_Process/)
**Safeguard 3.1: Establish and Maintain a Data Management Process**
*Develop and maintain a data management process addressing data sensitivity, owner identification, handling, retention, and disposal.*
- [5_UNIFIED_CIS_3_1_MASTER_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.1_Data_Management_Process/5_UNIFIED_CIS_3_1_MASTER_MATRIX.csv) – Master matrix correlating GCP resources, storage classes, classification, and lifecycle rules.
- [CIS_3.1_DATA_MANAGEMENT_REPORT_BUCKETS.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.1_Data_Management_Process/CIS_3.1_DATA_MANAGEMENT_REPORT_BUCKETS.md) – Enterprise storage bucket governance and management process report.
- [cis_3_1_bucket_inventory.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.1_Data_Management_Process/cis_3_1_bucket_inventory.csv) – Inventory of cloud storage resources under management.
- [cis_3_1_data_matrix.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.1_Data_Management_Process/cis_3_1_data_matrix.csv) – Data handling and sensitivity governance matrix.

---

### 2. [CIS_3.2_Data_Inventory](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/)
**Safeguard 3.2: Establish and Maintain a Data Inventory**
*Establish and maintain an inventory of the enterprise’s data, focusing on sensitive and business-critical data stores.*
- [CIS_3_DATA_STORES_INVENTORY.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/CIS_3_DATA_STORES_INVENTORY.csv) – Primary inventory of all active data stores (Cloud SQL, GCS, Qdrant, Secret Manager, Cloud Logging).
- [CIS_3_TECHNICAL_DATA_INVENTORY.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/CIS_3_TECHNICAL_DATA_INVENTORY.md) – Deep technical data inventory specifying volume, retention, residency, and encryption.
- [2_cloud_sql_catalog.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/2_cloud_sql_catalog.csv) – Complete catalog of Cloud SQL relational database tables and schemas.
- [3_storage_buckets_catalog.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/3_storage_buckets_catalog.csv) – GCS bucket catalog with classification, region, and security postures.
- [4_qdrant_collections_catalog.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/4_qdrant_collections_catalog.csv) – Qdrant vector database collection inventory.
- [6_CIS_3_TECHNICAL_DATA_INVENTORY.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/6_CIS_3_TECHNICAL_DATA_INVENTORY.csv) – Technical inventory matrix.
- [CIS_3.2_STORAGE_BUCKETS_CLASSIFIED_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/CIS_3.2_STORAGE_BUCKETS_CLASSIFIED_MATRIX.csv) – Storage bucket classification breakdown.
- [CIS_3.2_SDP_PROFILING_EVIDENCE.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/CIS_3.2_SDP_PROFILING_EVIDENCE.csv) – Sensitive Data Protection discovery and profiling evidence.
- [CIS_3_CLOUD_SQL_DATA_INVENTORY.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/CIS_3_CLOUD_SQL_DATA_INVENTORY.md) – Database structure and sensitive column breakdown.
- [Appraiso_Realtime_Secrets_and_Logs_Matrix.xlsx](file:///d:/appraiso-demo/CIS3Files/CIS_3.2_Data_Inventory/Appraiso_Realtime_Secrets_and_Logs_Matrix.xlsx) – Live discovered secrets and log sinks across NPD, QA, and PROD.

---

### 3. [CIS_3.3_Access_Control](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/)
**Safeguard 3.3: Configure Data Access Control Lists**
*Configure access control lists for data stores to ensure least-privilege access.*
- [ITEM_2_RUNTIME_IAM_PROOF.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/ITEM_2_RUNTIME_IAM_PROOF.txt) – IAM least-privilege evidence showing dedicated service accounts, KMS roles, and zero public access.
- [CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt) – Cloud SQL access controls (Private IP, SSL/TLS enforcement, IAM DB authentication).
- [CIS_3_SECRETS_AND_LOGS_AUDIT_PROOF_NPD.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/CIS_3_SECRETS_AND_LOGS_AUDIT_PROOF_NPD.md) & [.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/CIS_3_SECRETS_AND_LOGS_AUDIT_PROOF_NPD.json) – Secret Manager and Logging IAM access control audit proof.
- [validate_cis_buckets.ps1](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/validate_cis_buckets.ps1) & [.sh](file:///d:/appraiso-demo/CIS3Files/CIS_3.3_Access_Control/validate_cis_buckets.sh) – Automated validation scripts for Uniform Bucket-Level Access (UBLA) and Public Access Prevention (PAP).

---

### 4. [CIS_3.4_Data_Retention](file:///d:/appraiso-demo/CIS3Files/CIS_3.4_Data_Retention/)
**Safeguard 3.4: Enforce Data Retention**
*Enforce data retention based on the enterprise data management process, meeting regulatory and business requirements.*
- [CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.4_Data_Retention/CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.md) – Enterprise retention policy specifying timelines (7d, 90d, 365d, 7y) per data class.
- [CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.4_Data_Retention/CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.txt) – Plaintext retention specification.
- [CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.4_Data_Retention/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md) – Live audit proof showing GCS lifecycle management, soft-delete, and Cloud SQL backup retention.
- [CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.4_Data_Retention/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv) – Matrix mapping each data category to its specific retention duration and disposal trigger.
- [CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.4_Data_Retention/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt) – Policy narrative for audit sign-off.

---

### 5. [CIS_3.5_Data_Disposal](file:///d:/appraiso-demo/CIS3Files/CIS_3.5_Data_Disposal/)
**Safeguard 3.5: Securely Dispose of Data**
*Securely dispose of data as outlined in the data management process, ensuring data cannot be recovered.*
- [sp_Appraiso_Data_Disposal_Routine.sql](file:///d:/appraiso-demo/CIS3Files/CIS_3.5_Data_Disposal/sp_Appraiso_Data_Disposal_Routine.sql) – Automated database stored procedure implementing soft-delete, cryptographic zeroing, and hard-purge routines.
- [CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.5_Data_Disposal/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv) – Disposal mechanisms defined per classification tier.
- [CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.5_Data_Disposal/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt) – Cryptographic disposal policy and non-reliance on key destruction without MSXI CMEK ownership.
- [CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.5_Data_Disposal/CIS_3_4_DATA_RETENTION_AND_DISPOSAL_SPECIFICATION.txt) – Operational disposal procedures across GCS, Cloud SQL, and Qdrant.

---

### 6. [CIS_3.6_Data_Management_Standard](file:///d:/appraiso-demo/CIS3Files/CIS_3.6_Data_Management_Standard/)
**Safeguard 3.6: Encrypt Data on End-User Devices & Enforce Enterprise Data Standards**
*Obtain MSXI approval for data classification, residency, encryption, retention, and disposal; inventory data stores/flows; enforce least-privilege IAM, private data paths, TLS, GCS PAP/UBLA, and protect data on end-user devices.*
- [CIS_3_6_DATA_MANAGEMENT_AND_ENDPOINT_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.6_Data_Management_Standard/CIS_3_6_DATA_MANAGEMENT_AND_ENDPOINT_SPECIFICATION.md) – Comprehensive standard document covering the 4 approval pillars, zero local data architecture, Microsoft Intune MDM, and BitLocker/FileVault encryption.
- [CIS_3_6_DATA_MANAGEMENT_AND_ENDPOINT_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.6_Data_Management_Standard/CIS_3_6_DATA_MANAGEMENT_AND_ENDPOINT_SPECIFICATION.txt) – Plaintext endpoint and management baseline specification.
- [CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.6_Data_Management_Standard/CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt) – Technical inventory and data flow controls.
- [ITEM_2_RUNTIME_IAM_PROOF.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.6_Data_Management_Standard/ITEM_2_RUNTIME_IAM_PROOF.txt) – Verification of private network routing, IAM restrictions, and TLS enforcement.

---

### 7. [CIS_3.7_Data_Classification](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/)
**Safeguard 3.7: Establish and Maintain a Data Classification Scheme**
*Define and confirm the MSXI classification taxonomy; map each Appraiso data category and component; associate required encryption, access, retention, logging, and sharing controls; review annually.*
- [CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_SPECIFICATION.md) – Enterprise data classification policy defining Confidential, Internal, and Public tiers and annual review lifecycle.
- [CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_REPORT.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/CIS_3_7_DATA_CLASSIFICATION_AND_HANDLING_REPORT.txt) – Technical handling and audit review specification.
- [CIS_3_7_DATA_CLASSIFICATION_HANDLING_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/CIS_3_7_DATA_CLASSIFICATION_HANDLING_MATRIX.csv) – Detailed matrix mapping all 10 Appraiso data categories to classification, encryption (in-transit/at-rest), access control, retention, and DLP rules.
- [CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv) – Classified schema mapping for relational databases.
- [CIS_3_LOGS_CLASSIFIED_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/CIS_3_LOGS_CLASSIFIED_MATRIX.csv) – Classified audit and telemetry log matrix.
- [CIS_3_SECRETS_CLASSIFIED_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/CIS_3_SECRETS_CLASSIFIED_MATRIX.csv) – Classified secrets catalog.
- [MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx](file:///d:/appraiso-demo/CIS3Files/CIS_3.7_Data_Classification/MSXI_Appraiso_Data_Classification_Register_v1.2_updated.docx) – MSXI Enterprise Data Classification Register document.

---

### 8. [CIS_3.8_Data_Flows](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/)
**Safeguard 3.8: Document Data Flows**
*Document data flows across applications, databases, cloud platforms, and internal/external boundaries. Review annually and upon material changes.*
- [Appraiso_Data_Flows_CIS_3.8.pptx](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/Appraiso_Data_Flows_CIS_3.8.pptx) – Authoritative target-state architecture presentation deck prepared by Miracle Software Systems for MSXI Data Owner.
- [CIS_3_DATA_FLOWS_INVENTORY.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/CIS_3_DATA_FLOWS_INVENTORY.csv) – Master catalog of all 30 target-state flows (`F01` to `F30`) detailing Source, Destination, Data Class, Protocol, Port, Authentication Mechanism, In-Transit & At-Rest Encryption, Project/Environment, and Service Provider.
- [CIS_3_TECHNICAL_DATA_INVENTORY.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/CIS_3_TECHNICAL_DATA_INVENTORY.md) – Architectural specification with 5 Mermaid visual diagrams mapping the 5 slide domains, the 30-flow matrix, 12 tracked open decisions with assigned engineering owners, and annual review policies.
- [CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt) – Unified plaintext specification detailing Part A (Data Stores Inventory DC-01 to DC-22), Part B (30 Network Flows F01 to F30), Part C (12 Tracked Decisions), and Part D (Annual Review Cadence & 6 Material Change Triggers).
- [CIS_3_8_DATA_FLOWS_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/CIS_3_8_DATA_FLOWS_PROOF.md) – Executive compliance proof markdown report (100% Pass).
- [CIS_3_8_DATA_FLOWS_PROOF.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/CIS_3_8_DATA_FLOWS_PROOF.json) – Automated verification proof JSON artifact.

---

### 9. [CIS_3.10_Encryption_In_Transit](file:///d:/appraiso-demo/CIS3Files/CIS_3.10_Encryption_In_Transit/)
**Safeguard 3.10: Encrypt Sensitive Data in Transit**
*Encrypt all sensitive data in transit across public networks, cloud APIs, database connections, and internal service calls.*
- [CIS_3_10_IN_TRANSIT_ENCRYPTION_AND_BACKBONE_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.10_Encryption_In_Transit/CIS_3_10_IN_TRANSIT_ENCRYPTION_AND_BACKBONE_SPECIFICATION.md) – Comprehensive specification covering all services and Google internal backbone (ALTS).
- [CIS_3_10_IN_TRANSIT_ENCRYPTION_AND_BACKBONE_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.10_Encryption_In_Transit/CIS_3_10_IN_TRANSIT_ENCRYPTION_AND_BACKBONE_SPECIFICATION.txt) – Easy-to-understand plain text specification for auditor review.
- [CIS_3_10_IN_TRANSIT_ALL_SERVICES_PROOF.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.10_Encryption_In_Transit/CIS_3_10_IN_TRANSIT_ALL_SERVICES_PROOF.json) – Multi-service cryptographic handshake proof across all GCP and external APIs.
- [CIS_3_10_GCS_IN_TRANSIT_ENCRYPTION_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.10_Encryption_In_Transit/CIS_3_10_GCS_IN_TRANSIT_ENCRYPTION_PROOF.md) – Dedicated storage audit proof.
- [CIS_3_10_ENCRYPTION_IN_TRANSIT_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.10_Encryption_In_Transit/CIS_3_10_ENCRYPTION_IN_TRANSIT_MATRIX.csv) – Master matrix cataloging all 8 resource endpoints, ports, TLS versions, and cipher suites.
- [verify_cis_3_10_in_transit_encryption.py](file:///d:/appraiso-demo/scripts/verify_cis_3_10_in_transit_encryption.py) – Automated validation script integrated into GitHub Actions CI/CD.

---

### 10. [CIS_3.11_Encryption_At_Rest](file:///d:/appraiso-demo/CIS3Files/CIS_3.11_Encryption_At_Rest/)
**Safeguard 3.11: Encrypt Sensitive Data at Rest**
*Encrypt all sensitive data at rest on enterprise storage, databases, backups, logs, and secret repositories.*
- [CIS_3_11_ENCRYPTION_AT_REST_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.11_Encryption_At_Rest/CIS_3_11_ENCRYPTION_AT_REST_SPECIFICATION.md) – Comprehensive specification covering AES-256 envelope encryption, GMEK vs CMEK governance, and ready-to-deploy Cloud KMS blueprint.
- [CIS_3_11_ENCRYPTION_AT_REST_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.11_Encryption_At_Rest/CIS_3_11_ENCRYPTION_AT_REST_SPECIFICATION.txt) – Plain text auditor policy and key governance document.
- [CIS_3_11_AT_REST_ENCRYPTION_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.11_Encryption_At_Rest/CIS_3_11_AT_REST_ENCRYPTION_PROOF.md) – Read-only baseline audit proof asserting 100% AES-256 encryption across storage tiers.
- [CIS_3_11_AT_REST_ENCRYPTION_PROOF.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.11_Encryption_At_Rest/CIS_3_11_AT_REST_ENCRYPTION_PROOF.json) – Machine-readable JSON cryptographic audit record.
- [CIS_3_11_ENCRYPTION_AT_REST_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.11_Encryption_At_Rest/CIS_3_11_ENCRYPTION_AT_REST_MATRIX.csv) – Detailed matrix mapping storage media, algorithms, key rotation, and backup encryption.
- [verify_cis_3_11_at_rest_encryption.py](file:///d:/appraiso-demo/scripts/verify_cis_3_11_at_rest_encryption.py) – Automated read-only verification script.

---

### 11. [CIS_3.12_Data_Segmentation](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/)
**Safeguard 3.12: Segment Data Processing and Storage Based on Sensitivity**
*Segment data processing and storage based on sensitivity. Do not process sensitive data on enterprise assets intended for lower-sensitivity data.*
- [CIS_3_12_DATA_SEGMENTATION_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_SPECIFICATION.md) – Comprehensive multi-tier architectural specification covering GCS physical bucket separation, Cloud SQL private VPC/schema tiering, Secret Manager per-secret IAM, Qdrant PII exclusion, Cloud Run gVisor sandboxing, and Vertex AI enterprise boundaries.
- [CIS_3_12_DATA_SEGMENTATION_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_SPECIFICATION.txt) – Plain text auditor policy and technical segmentation specification.
- [CIS_3_12_DATA_SEGMENTATION_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_MATRIX.csv) – Master segmentation matrix cross-referencing all 12 data categories (DC-01 to DC-12) to sensitivity tiers, storage assets, compute engines, network perimeters, and cross-tier isolation controls.
- [CIS_3_12_DATA_SEGMENTATION_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_PROOF.md) – Automated verification audit proof report certifying 100% compliance across all 7 evaluated components.
- [CIS_3_12_DATA_SEGMENTATION_PROOF.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_PROOF.json) – Machine-readable JSON compliance audit proof.
- [CIS_3_12_DATA_SEGMENTATION_DISCOVERY_MANIFEST.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.12_Data_Segmentation/CIS_3_12_DATA_SEGMENTATION_DISCOVERY_MANIFEST.json) – Automated discovery manifest with dual-mode support (offline baseline today, live GCP APIs next week).
- [verify_cis_3_12_data_segmentation.py](file:///d:/appraiso-demo/scripts/verify_cis_3_12_data_segmentation.py) – Automated read-only verification engine testing all infrastructure boundaries.
- [fetch_cis_3_12_data_segmentation.py](file:///d:/appraiso-demo/scripts/fetch_cis_3_12_data_segmentation.py) – Dynamic discovery script for live GCP cloud environments.

---

### 12. [CIS_3.13_DLP_Data_Protection](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/)
**Safeguard 3.13: Deploy a Data Loss Prevention Solution**
*Deploy an automated Data Loss Prevention (DLP) solution to identify all sensitive data stored, processed, or transmitted the enterprise is responsible for, and to detect and prevent unauthorized exfiltration and exposure.*
- [CIS_3_13_DLP_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_SPECIFICATION.md) – Comprehensive multi-resource architectural specification detailing Cloud DLP 4-tier detection mechanics (Luhn mod-10 algorithm, mod-11 VIN check digit, context proximity, OCR), GCS profiling, and architectural exclusions.
- [CIS_3_13_DLP_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_SPECIFICATION.txt) – Plain text auditor policy and technical DLP specification.
- [CIS_3_13_DLP_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_MATRIX.csv) – Master DLP matrix mapping all 12 data categories (DC-01 to DC-12) to DLP posture, 8 configured infoTypes, inspection mechanics, and compensating security controls.
- [CIS_3_13_DLP_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_PROOF.md) – Automated verification audit proof report certifying 100% compliance across all DLP controls.
- [CIS_3_13_DLP_PROOF.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_PROOF.json) – Machine-readable JSON compliance audit proof.
- [CIS_3_13_DLP_DISCOVERY_MANIFEST.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_DISCOVERY_MANIFEST.json) – Automated discovery manifest with dual-mode support (offline baseline today, live GCP APIs next week).
- [verify_cis_3_13_dlp.py](file:///d:/appraiso-demo/scripts/verify_cis_3_13_dlp.py) – Automated read-only verification engine testing all DLP IaC and inspection template configurations.
- [fetch_cis_3_13_dlp.py](file:///d:/appraiso-demo/scripts/fetch_cis_3_13_dlp.py) – Dynamic discovery script for live GCP cloud environments.
- [CIS_3_13_DLP_LOGS_AND_SECRETS_EVALUATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_LOGS_AND_SECRETS_EVALUATION.md) – Comprehensive evaluation comparing Cloud DLP/SDP inspection with preventative architectural isolation for secrets and logging.
- [CIS_3_13_DLP_LOGS_AND_SECRETS_EVALUATION_REPORT.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_13_DLP_LOGS_AND_SECRETS_EVALUATION_REPORT.txt) – Plaintext compliance evaluation report.
- [CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv) – Relational database classification matrix cataloging all 13 SQL tables and mapping high-risk PII columns (DealerUsers, Dealers, AuditorStaff) for targeted DLP discovery profiling.
- [CIS_3.2_SDP_PROFILING_EVIDENCE.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/CIS_3.2_SDP_PROFILING_EVIDENCE.csv) – Live GCP Sensitive Data Protection profiling output from DEV certifying active profiling on evidence buckets.
- [deploy_dlp.ps1](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/deploy_dlp.ps1) – Automated PowerShell script for provisioning Cloud DLP inspection templates and jobs.
- [validate_cis_sdp.ps1](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/validate_cis_sdp.ps1) & [.sh](file:///d:/appraiso-demo/CIS3Files/CIS_3.13_DLP_Data_Protection/validate_cis_sdp.sh) – Verification scripts for Sensitive Data Protection scanning and de-identification.

---

### 13. [CIS_3.14_Audit_Logging](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/)
**Safeguard 3.14: Log Sensitive Data Access**
*Log all access and modifications to sensitive data, storing logs in immutable, secure storage.*
- [CIS_3_14_AUDIT_LOGGING_SPECIFICATION.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_SPECIFICATION.md) – Comprehensive two-tier audit logging architecture specification detailing Cloud Audit Data Access logs (GCS, Secrets, SQL Admin), central 365-day locked compliance bucket, and the immutable SQL Server ledger.
- [CIS_3_14_AUDIT_LOGGING_SPECIFICATION.txt](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_SPECIFICATION.txt) – Plain text technical specification for regulatory binders.
- [CIS_3_LOGS_CLASSIFIED_MATRIX.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_LOGS_CLASSIFIED_MATRIX.csv) & [.xlsx](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_LOGS_CLASSIFIED_MATRIX.xlsx) – Master classified catalog of all 13 log streams, retention tiers, tamper resistance, and sensitivity classifications.
- [CIS_3_14_AUDIT_LOGGING_PROOF.md](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_PROOF.md) – Automated verification audit proof report certifying 100% compliance across Cloud Audit Logs, Application Ledger, and Log Matrix.
- [CIS_3_14_AUDIT_LOGGING_PROOF.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_PROOF.json) – Machine-readable JSON compliance audit record.
- [CIS_3_14_AUDIT_LOGGING_DISCOVERY_MANIFEST.json](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/CIS_3_14_AUDIT_LOGGING_DISCOVERY_MANIFEST.json) – Dynamic discovery manifest with dual-mode support (offline baseline today, live GCP APIs next week).
- [verify_cis_3_14_audit_logging.py](file:///d:/appraiso-demo/scripts/verify_cis_3_14_audit_logging.py) – Automated verification engine asserting all logging IaC configurations and SQL triggers.
- [fetch_cis_3_14_audit_logging.py](file:///d:/appraiso-demo/scripts/fetch_cis_3_14_audit_logging.py) – Dynamic discovery script for live GCP cloud environments.
- [NPD_Logs_Matrix.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/NPD_Logs_Matrix.csv), [QA_Logs_Matrix.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/QA_Logs_Matrix.csv), [PROD_Logs_Matrix.csv](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/PROD_Logs_Matrix.csv) – Real-time discovered environment-specific log sinks.
- [verify_cis_secrets_and_logs.py](file:///d:/appraiso-demo/CIS3Files/CIS_3.14_Audit_Logging/verify_cis_secrets_and_logs.py) – Live gcloud verification script asserting Cloud Audit Logs, Cloud Storage access logs, and retention policies.

---
*Created for MSXI / Appraiso CIS Controls v8.1 Compliance Certification.*
