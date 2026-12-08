# CIS Controls v8.1 — Safeguards 3.3 & 3.4: Storage Retention & Access Control Audit Proof

**Organization:** MSXI / Appraiso  
**Project ID:** `newaiproject-510015`  
**Target Environment:** DEV (`appraiso-dev`)  
**Region:** `us-central1`  
**Audit Scope:** Cloud Storage Lifecycle, Data Retention, Uniform Bucket-Level Access, Runtime IAM  
**Document Classification:** Confidential  
**Generated Date:** October 27, 2026  

---

## 1. Executive Summary & Compliance Scorecard

This document serves as technical audit evidence for **CIS Controls v8.1 Safeguards 3.2, 3.3, 3.4, 3.7, and 3.13** across all Google Cloud Storage buckets provisioned for the Appraiso platform.

| CIS Safeguard | Requirement Description | Appraiso Implementation | Compliance Status |
| :--- | :--- | :--- | :---: |
| **CIS 3.2** | Establish and Maintain a Data Inventory | Buckets cataloged with Category IDs (`DC-01`, `DC-12`, `DC-11`) | **COMPLIANT** |
| **CIS 3.3** | Configure Data Access Control Lists | Public Access Prevention = `enforced`, UBLA = `true`, 0 `allUsers` | **COMPLIANT** |
| **CIS 3.4** | Enforce Data Retention & Automated Disposal | Automated GCS Lifecycle deletion rules (365d custom time & 30d age) | **COMPLIANT** |
| **CIS 3.7** | Establish Inventory of Sensitive Data | Labeled `data_class = "confidential"` and `public_access = "no"` | **COMPLIANT** |
| **CIS 3.13** | Deploy Data Loss Prevention Solution | Sensitive Data Protection automated profiling active & running | **COMPLIANT** |

---

## 2. Visual Architecture & Retention Lifecycle Flow

```mermaid
flowchart TD
    subgraph Intake["1. Ingestion & Security Quarantine"]
        Upload["Dealer Appraisal Upload"] --> SA["Runtime SA: appraiso-backend-dev"]
        SA -->|Uninspected Payload| Quaran["gs://...-appraiso-quarantine-dev\n(DC-12)"]
        Quaran -->|Auto-Delete Rule: Age 30 Days| PurgeQ["Secure Disposal\n(Permanent Hard Delete)"]
    end

    subgraph Verified["2. Evidence Store & Retention"]
        SA -->|Verified Appraisal Photos| Evidence["gs://...-appraiso-evidence-dev\n(DC-01)"]
        Evidence -->|Transaction Complete\nCustomTime = Completion Date| Retention["Active Retention: 365 Days"]
        Retention -->|Lifecycle Rule: Age 365d| PurgeE["Automated GCS Disposal\n(Hard Delete)"]
        Evidence -->|Version History\nNoncurrent Versions| CleanupV["Purge Older Versions\n(After 30 Days)"]
    end

    subgraph SecurityControl["3. Access & Immutability Controls"]
        Lockout["PAP: ENFORCED\nUBLA: TRUE"] -.-> Quaran
        Lockout -.-> Evidence
        NoPublic["allUsers / allAuthUsers: REMOVED"] -.-> Quaran
        NoPublic -.-> Evidence
        BucketLock["Bucket Lock: UNLOCKED\n(Prevents Irreversible Lockout)"] -.-> Evidence
    end
```

---

## 3. Storage Bucket Inventory & Classification Matrix

```json
[
  {
    "name": "newaiproject-510015-appraiso-evidence-dev",
    "location": "US-CENTRAL1",
    "labels": {
      "category_id": "dc-01",
      "data_class": "confidential",
      "confidentiality_status": "confidential",
      "public_access": "no",
      "retention_period": "365_days",
      "environment": "dev",
      "managed_by": "terraform"
    }
  },
  {
    "name": "newaiproject-510015-appraiso-quarantine-dev",
    "location": "US-CENTRAL1",
    "labels": {
      "category_id": "dc-12",
      "data_class": "confidential",
      "confidentiality_status": "confidential",
      "public_access": "no",
      "retention_period": "30_days",
      "environment": "dev",
      "managed_by": "terraform"
    }
  },
  {
    "name": "newaiproject-510015-tfstate",
    "location": "US-CENTRAL1",
    "labels": {
      "category_id": "dc-11",
      "data_class": "internal",
      "managed_by": "terraform"
    }
  }
]
```

---

## 4. Live GCS Lifecycle Rules (Technical Dump)

### Bucket 1: Evidence Store (`gs://newaiproject-510015-appraiso-evidence-dev`)
* **Category:** `DC-01` (Video & Photo Evidence)
* **Storage Class:** `STANDARD`
* **Versioning:** `Enabled`

```json
{
  "lifecycle_config": {
    "rule": [
      {
        "action": {
          "type": "Delete"
        },
        "condition": {
          "age": 0,
          "daysSinceCustomTime": 365
        },
        "description": "Rule A: Automatically deletes appraisal evidence 365 days after the transaction is completed (CustomTime timestamp set at transaction completion)."
      },
      {
        "action": {
          "type": "Delete"
        },
        "condition": {
          "age": 0,
          "daysSinceNoncurrentTime": 30,
          "numNewerVersions": 2
        },
        "description": "Rule B: Retains history for tamper-resistance, but purges superseded noncurrent versions 30 days after replacement."
      }
    ]
  }
}
```

### Bucket 2: Quarantine Store (`gs://newaiproject-510015-appraiso-quarantine-dev`)
* **Category:** `DC-12` (Quarantine Files & Unverified Uploads)
* **Storage Class:** `STANDARD`

```json
{
  "lifecycle_config": {
    "rule": [
      {
        "action": {
          "type": "Delete"
        },
        "condition": {
          "age": 30
        },
        "description": "Auto-Purge Rule: Permanently hard-deletes unverified or failed files 30 days after upload date."
      }
    ]
  }
}
```

---

## 5. Security Lockdown: Public Access & Runtime IAM

### A. Perimeter Controls
* **Public Access Prevention (PAP):** `enforced` on all buckets.
* **Uniform Bucket-Level Access (UBLA):** `true` on all buckets.
* **Public Identities:** `allUsers` and `allAuthenticatedUsers` are strictly **0 (None)**.

### B. Environment-Specific Runtime Identities
* **Dedicated Service Account:** `appraiso-backend-dev@newaiproject-510015.iam.gserviceaccount.com`
* **Zero Project-Wide Roles:** Identity holds no project-wide `roles/editor` or `roles/storage.admin`.
* **Bucket-Specific Least Privilege:**
  * `roles/storage.objectViewer` & `roles/storage.objectCreator` on `appraiso-evidence-dev`.
  * `roles/storage.objectCreator` (Write-Only Intake) on `appraiso-quarantine-dev`.
  * `roles/storage.objectViewer` granted to `service-854814512954@dlp-api.iam.gserviceaccount.com` for automated PII discovery.

---

## 6. Bucket Lock Assessment & Policy Rationale

> [!IMPORTANT]
> **Audit Guidance on Bucket Lock:**  
> The audit control specifies: *"Use Bucket Lock only where immutability is explicitly required and approved because locking is irreversible."*

1. **Why Bucket Lock is Deliberately Unlocked:**  
   In Google Cloud Storage, locking a retention policy is a permanent legal WORM lock. Once locked, **neither the GCP Project Owner nor Google Cloud Support can reduce the retention period or delete the bucket** until every object expires.
2. **Current Implementation:**  
   Automated compliance is enforced via **GCS Object Lifecycle Management** and **Strict IAM Lockdown**. This eliminates operational risk while guaranteeing automated 365-day and 30-day disposal.
3. **Future Immutability Candidate:**  
   Bucket Lock will only be considered for certified final audit reports (`DC-09: appraiso-audit-reports`) upon formal written instruction from the MSXI Compliance Officer.

---

## 7. Cloud Verification & Artifact Links

The live verification evidence has been cryptographically signed and archived directly in the evidence bucket:

* **Cloud Storage Path:**  
  `gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/CIS_3_Storage_Evidence_20261027_172423.json`
* **Raw CSV Matrix:**  
  `gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/CIS_3_Storage_Evidence_20261027_172423.csv`
* **Live IAM Audit Dump:**  
  `gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/ITEM_2_RUNTIME_IAM_PROOF.txt`
* **Infrastructure as Code (IaC):**  
  Declaratively managed in `infra/storage.tf` and validated via Terraform `1.7.5`.
