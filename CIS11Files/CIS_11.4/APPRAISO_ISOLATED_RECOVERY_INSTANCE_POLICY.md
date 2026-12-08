# Appraiso Enterprise Isolated Recovery Instance Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 11.4 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-11.4` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard |
| **Effective Date** | November 13, 2026 |
| **Next Review Date** | November 13, 2027 (Annual Review Cadence) |
| **Document Owner** | Head of Cloud Security & Disaster Recovery Lead |
| **Target Scope** | All Appraiso GCP Workload Projects (`newaiproject-510015`, NPD `smart-audit-engine-npd`, QA `smart-audit-engine-qa`, PROD `smart-audit-engine-prd`) |

---

## 1. Purpose & Objective

This policy formally establishes Appraiso's **Isolated Instance of Recovery Data** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.4 — Establish and Maintain an Isolated Instance of Recovery Data, IG1)**.

> **CIS Safeguard 11.4 Requirement:**  
> *"Establish and maintain an isolated instance of recovery data, such as offline, at an offsite location, or in a cloud storage service with an isolated access profile."*

The primary objective is to guarantee an **out-of-band, ransomware-proof recovery baseline**:
Even if an adversary or rogue identity compromises administrator privileges in a live production project, they are **cryptographically and architecturally prevented from destroying or tampering with the isolated recovery data**.

---

## 2. Core Architecture: The Isolated Recovery Vault & Isolated Access Profile

Appraiso achieves CIS 11.4 compliance using Google Cloud's native **Dual-Layer Isolation Model**:

```mermaid
flowchart TD
    subgraph WorkloadProject["1. Workload Projects (DEV / NPD / QA / PROD)"]
        LiveSQL["Cloud SQL Database (MS SQL)"]
        LiveGCS["Live Vehicle Evidence & Reports"]
        RuntimeSA["Runtime Service Account (appraiso-backend)"]
    end

    subgraph VaultBoundary["2. Isolated Recovery Boundary (Isolated Access Profile)"]
        VaultBucket["gs://${PROJECT}-appraiso-recovery-vault-${ENV}\n(Dual-Region / Multi-Region Storage)"]
        WORMLock["GCS Object Retention Lock (WORM)\n(Physical immutability - undeletable by ANY admin)"]
        SoftDelete["7-Day Soft Delete Recovery Buffer"]
        IsolatedIAM["Isolated IAM Profile:\nZERO permissions for runtime SA\nRestricted strictly to SecOps / DR Lead"]
    end

    LiveSQL -->|Daily Automated Export (03:00 UTC)| VaultBucket
    LiveGCS -->|Storage Transfer / Version Sync| VaultBucket
    RuntimeSA -.->|BLOCKED: No IAM Role / No Write / No Delete| VaultBucket
```

### 2.1 Layer 1: Dedicated Recovery Vault Bucket
* **Resource Address:** `gs://${PROJECT_ID}-appraiso-recovery-vault-${ENV}`
* **Storage Location:** Multi-Region or Dual-Region (`US` or `EU`), providing geographical isolation from the primary workload zone.
* **Perimeter Lockdown:** `public_access_prevention = "enforced"` and `uniform_bucket_level_access = true`.

### 2.2 Layer 2: GCS Object Retention Lock (WORM Immutability)
* Google Cloud Storage **Bucket Lock / Retention Policy** is enabled on the recovery vault.
* **Immutability Guarantee:** Once locked, objects placed into this vault **cannot be deleted or overwritten by anyone—including the Google Cloud Project Owner or Organization Administrator**—until the retention period (90 days for general backups, 6 years for certified appraisal reports) has elapsed.

### 2.3 Layer 3: Isolated Access Profile (Zero Runtime Access)
* **Zero Production Runtime Permissions:** The production application service account (`appraiso-backend-${ENV}`) is **completely excluded** from the recovery vault. It holds zero read, write, or delete permissions.
* **Administrative Separation:** Only designated Disaster Recovery / Cloud Security principals holding hardware-backed MFA are authorized to configure replication sinks or access recovery payloads.

---

## 3. In-Scope Replicated Assets vs. Excluded Systems

### 3.1 In-Scope Assets Replicated to the Isolated Vault
1. **Cloud SQL Automated Dumps (`ISO-SQL-01`):** Daily exports of database schemas and data (`dbo.AppraisalJobs`, `dbo.DealerUsers`, `dbo.Dealers`) dispatched to `gs://...-appraiso-recovery-vault-${ENV}/sql-dumps/`.
2. **Signed Audit PDF Reports (`ISO-GCS-01`):** Certified vehicle inspection PDF reports and digital signatures copied to `gs://...-appraiso-recovery-vault-${ENV}/audit-reports/` with multi-year WORM lock.
3. **Critical Vehicle Evidence Media (`ISO-GCS-02`):** Primary appraisal photographic evidence replicated to `gs://...-appraiso-recovery-vault-${ENV}/evidence-archive/`.
4. **Terraform Remote State & Secrets (`ISO-IAC-01`, `ISO-SEC-01`):** Versioned IaC state and Secret Manager multi-region automatic replication.
5. **OEM Program Guided Documents (`ISO-DOC-01`):** Core reference guides archived in the isolated vault.

### 3.2 Formal Exclusion / Paused Status: Qdrant Vector DB (`ISO-VEC-01`)
* **Status:** **EXCLUDED & PAUSED FROM CIS 11.4.**
* **Rationale:** Appraiso architecture is transitioning away from the standalone Qdrant GCE VM to a managed cloud vector service (such as Google Vertex AI Vector Search or Cloud SQL vector extensions).
* Legacy VM-level disk snapshots and Qdrant GCS bucket backups are deliberately paused during this architecture evaluation and are excluded from the isolated vault replication scope.

---

## 4. Disaster Recovery Cutover & Air-Gap Validation Runbook

During an extreme ransomware or catastrophic project compromise event:
1. **Declare Disaster Recovery State:** Activate the Incident Response Team; revoke all existing IAM access tokens and Workload Identity Federation sessions.
2. **Deploy Clean Destination:** Provision a pristine target GCP environment from verified Git IaC (`SnehaMadhuriJangam/appraisoterraform`).
3. **Pull from Isolated Recovery Vault:** Extract the last known uncompromised Cloud SQL export and signed audit reports from `gs://${PROJECT_ID}-appraiso-recovery-vault-${ENV}`.
4. **Integrity Check:** Verify MD5/CRC32C checksums and run database consistency checks (`DBCC CHECKDB`).
5. **Resume Workloads:** Point clean Cloud Run container instances to the restored database.

---

## 5. Day-1 Infrastructure Implementation Standard (Method A)

Appraiso enforces **Method A (Terraform Day-1 Provisioning)**:
* Standardized templates in [`CIS11Files/CIS_11.4/terraform/`](./terraform/) declare:
  * `isolated_recovery_vault.tf`: Provisions the dual-region GCS vault with `versioning`, 7-day soft-delete, and WORM retention policy locking.
  * `isolated_access_profile_iam.tf`: Strictly isolates IAM access profiles, granting zero access to application runtime identities.
  * `sql_isolated_export_storage.tf`: Configures automated Cloud SQL export storage pathways.

---

## 6. Annual Review & Maintenance Mandate

In strict compliance with CIS Control 11:
1. This policy and the [`ISOLATED_RECOVERY_INSTANCE_MATRIX.csv`](./ISOLATED_RECOVERY_INSTANCE_MATRIX.csv) must be reviewed every **12 months**.
2. Any major architecture migration (including completing the Qdrant replacement with Vertex AI Vector Search) triggers an immediate update to this document.
3. Review outcomes are logged in [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md).
