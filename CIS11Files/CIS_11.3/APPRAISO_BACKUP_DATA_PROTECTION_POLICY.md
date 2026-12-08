# Appraiso Enterprise Backup Data Protection Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 11.3 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-11.3` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard |
| **Effective Date** | November 13, 2026 |
| **Next Review Date** | November 13, 2027 (Annual Review Cadence) |
| **Document Owner** | Head of Cloud Security & Platform Engineering |
| **Target Scope** | All Appraiso GCP Workload Projects (`newaiproject-510015`, NPD `smart-audit-engine-npd`, QA `smart-audit-engine-qa`, PROD `smart-audit-engine-prd`) |

---

## 1. Purpose & Objective

This policy formally establishes the mandatory **Security and Protection Controls for Recovery Data** in compliance with **CIS Critical Security Control 11 (Safeguard 11.3 — Protect Recovery Data, IG1)**.

> **CIS Safeguard 11.3 Requirement:**  
> *"Protect recovery data with controls equivalent to or stronger than the original data. This includes controls like encryption, data integrity checks, and access controls."*

The core principles enforced by this standard are:
1. **Cryptographic Protection:** All recovery data, automated backups, and snapshots must be encrypted at rest and in transit with standards equal to or exceeding production data.
2. **Access Isolation & Least Privilege:** Application runtime identities and compromised workload accounts must be physically prevented from altering, corrupting, or deleting backup points.
3. **Immutability & Integrity:** Backups must incorporate tamper-protection mechanisms (versioning, soft-delete, object retention locks, and cryptographic checksum validation) to defeat ransomware and accidental purge.
4. **Zero Public Exposure:** No backup bucket or recovery repository may ever be made publicly accessible on the internet.

---

## 2. Cryptographic Security Standards (Encryption at Rest & in Transit)

### 2.1 Encryption at Rest (FIPS 140-2 Validated AES-256)
* **Cloud SQL Backups & PITR Logs:** Encrypted at rest using **AES-256** (Google-Managed Encryption Keys or Cloud KMS Customer-Managed Encryption Keys / TDE).
* **Cloud Storage Recovery Buckets:** Encrypted by default using Google-Managed Encryption Keys (GMEK) **AES-256**, with CMEK support for sensitive OEM audit tiers (`audit_signed_bucket*`).
* **Compute Engine Persistent Disk Snapshots:** Encrypted using **AES-256** at the hypervisor block layer before writing to Google's distributed snapshot store.
* **Secret Manager Version History:** Encrypted with **Cloud KMS AES-256 HSM keys** in compliance with FIPS 140-2 Level 3.

### 2.2 Encryption in Transit (TLS 1.2+ & Private VPC Backbone)
* **Cloud SQL Database Connections:** Enforces `ssl_mode = "ENCRYPTED_ONLY"` via private VPC peering with public IP disabled (`ipv4_enabled = false`).
* **Cloud Storage APIs:** All object uploads, versions, and backup sync transfers travel via Google Front End (GFE) over **TLS 1.3 / TLS 1.2 HTTPS** only.
* **Compute Engine Snapshots:** Snapshot transfers occur strictly over Google's internal, encrypted private data center backbone.

---

## 3. Access Control & Strict Separation of Duties (IAM)

To prevent an attacker or compromised application container from destroying recovery data:

### 3.1 Application Runtime Service Account Restrictions (`appraiso-backend-${ENV}`)
* **Permitted Privileges:**
  * `roles/storage.objectViewer` on vehicle evidence (`DC-01`)
  * `roles/storage.objectCreator` on vehicle evidence (`DC-01`)
  * `roles/secretmanager.secretAccessor` on runtime credentials (`DC-08`)
* **Strictly Prohibited & Denied Privileges:**
  * **NO `roles/storage.admin`** or `roles/storage.legacyBucketOwner`
  * **NO permission to delete noncurrent object versions**
  * **NO `roles/cloudsql.admin`** or permission to delete Cloud SQL backups
  * **NO `roles/compute.admin`** or permission to delete persistent disk snapshots
  * **ZERO IAM access** to the isolated Recovery Vault bucket (`appraiso-recovery-vault-${ENV}`)

### 3.2 Backup & Recovery Administrative Roles
* Backup configuration changes, lifecycle rules, and retention adjustments are strictly restricted to:
  * Automated CI/CD Deployment Pipeline (`appraiso-deployer` Service Account via GitHub Workload Identity Federation)
  * Dedicated Cloud Security Lead / Platform Lead requiring multi-factor authentication (MFA).

---

## 4. Public Access Prevention & Perimeter Lockdown

Every Cloud Storage bucket hosting recovery data, snapshots, or backup exports must enforce:
1. **`public_access_prevention = "enforced"`:** Blocks public access even if an accidental IAM policy grants access to `allUsers` or `allAuthenticatedUsers`.
2. **`uniform_bucket_level_access = true`:** Disables legacy object-level Access Control Lists (ACLs), ensuring centralized IAM governance.

---

## 5. Data Integrity, Tamper Protection & Pre-Restore Validation

### 5.1 Object Immutability & Accidental Deletion Safeguards
* **Object Versioning:** Preserves previous versions of overwritten or deleted files automatically.
* **7-Day Soft Delete Policy (604,800 seconds):** Provides a guaranteed recovery buffer preventing immediate permanent purge even if an object delete command is executed.
* **Cloud SQL Deletion Protection:** Enforces `deletion_protection = true` to block accidental instance destruction.
* **Compute Engine Snapshot Protection:** Enforces `on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"`.

### 5.2 Cryptographic Integrity Verification
* **GCS Objects:** Automatically validated using Google Cloud **CRC32C** and **MD5** checksum hashes upon upload and download to ensure zero byte corruption.
* **Cloud SQL Restore Verification:** Prior to cutover, restored instances must pass database integrity checks (`DBCC CHECKDB` with `NO_INFOMSGS`).

---

## 6. Day-1 Infrastructure Implementation Standard (Method A)

Appraiso enforces **Method A (Terraform Day-1 Provisioning)**. The standardized security templates in [`CIS11Files/CIS_11.3/terraform/`](./terraform/) enforce:
* `hardened_recovery_buckets.tf`: Enforces `public_access_prevention = "enforced"`, `uniform_bucket_level_access = true`, versioning, and 7-day soft delete across all recovery stores.
* `backup_iam_protection.tf`: Binds runtime service accounts to least-privilege roles without backup destruction capabilities.
* `sql_backup_encryption.tf`: Enforces private IP, `ENCRYPTED_ONLY` SSL, and deletion protection on Cloud SQL.

---

## 7. Annual Review & Maintenance Mandate

In strict compliance with CIS Control 11:
1. This policy and the accompanying [`BACKUP_DATA_PROTECTION_MATRIX.csv`](./BACKUP_DATA_PROTECTION_MATRIX.csv) must be formally reviewed every **12 months**.
2. Any introduction of a new backup destination, cross-region replication path, or KMS key rotation triggers an immediate review.
3. Review outcomes are logged in [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md).
