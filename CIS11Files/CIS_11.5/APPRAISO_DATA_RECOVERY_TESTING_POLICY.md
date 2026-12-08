# Appraiso Enterprise Data Recovery Testing Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 11.5 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-11.5` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard |
| **Effective Date** | November 13, 2026 |
| **Next Review Date** | November 13, 2027 (Annual Review Cadence) |
| **Document Owner** | Head of Cloud Security & Platform Engineering |
| **Target Scope** | All Appraiso GCP Workload Projects (`newaiproject-510015`, NPD `smart-audit-engine-npd`, QA `smart-audit-engine-qa`, PROD `smart-audit-engine-prd`) |

---

## 1. Purpose & Objective

This policy formally establishes Appraiso's **Data Recovery Testing Operations** in strict compliance with **CIS Critical Security Control 11 (Safeguard 11.5 — Test Data Recovery, IG2)**.

> **CIS Safeguard 11.5 Requirement:**  
> *"Test data recovery of in-scope enterprise assets. Run tests on a predefined schedule, at a minimum of quarterly for a sampling of in-scope assets."*

The core objectives are to:
1. Guarantee that **backup data is restorable, valid, and uncorrupted** through scheduled, documented recovery drills.
2. Enforce a **predefined quarterly testing cadence** covering a representative sampling of all persistent business assets.
3. Validate that **measured Recovery Time Objectives (RTO)** and **Recovery Point Objectives (RPO)** strictly satisfy enterprise service level agreements.
4. Mandate that all restore drills execute in **non-destructive, isolated testing environments**, completely eliminating any risk of production disruption.

---

## 2. Predefined Quarterly Testing Schedule (Q1 – Q4 Cadence)

Appraiso conducts structured restore drills on a recurring quarterly schedule:

```mermaid
flowchart LR
    Q1["Q1 (January)\nCloud SQL PITR Clone\n(DBCC CHECKDB & Rows)"] --> Q2["Q2 (April)\nEvidence Media Restore\n(500 Photos / Checksums)"]
    Q2 --> Q3["Q3 (July)\nSigned Audit Reports\n(PDF Signatures & Vault)"]
    Q3 --> Q4["Q4 (October)\nFull Disaster Recovery\n(Clean Sandbox Rebuild)"]
```

### 2.1 Quarter 1 (January): Relational Database Recovery (Cloud SQL)
* **Scope & Sampling:** Cloud SQL database instance (`dbo.AppraisalJobs`, `dbo.DealerUsers`, `dbo.Dealers`, `dbo.AIAnalysisDetails`).
* **Test Method:** Cloud SQL Point-in-Time Recovery (PITR) non-destructive clone to an isolated verification instance (`appraiso-sql-test-clone`).
* **Integrity Validation:** Database consistency check (`DBCC CHECKDB WITH NO_INFOMSGS`) and row-count reconciliation against live tables.
* **Target RTO:** `<= 4 Hours` (Baseline Measured: 38 Minutes).

### 2.2 Quarter 2 (April): Vehicle Inspection Media & Storage Recovery
* **Scope & Sampling:** Random sample of 500 appraisal photos and video evidence from `gs://${PROJECT}-appraiso-evidence-${ENV}`.
* **Test Method:** Restoration of noncurrent object versions and soft-deleted test objects to an isolated staging bucket (`gs://${PROJECT}-appraiso-test-restore/evidence/`).
* **Integrity Validation:** Cryptographic CRC32C / MD5 checksum hash validation and binary image header verification.
* **Target RTO:** `<= 8 Hours` (Baseline Measured: 45 Minutes).

### 2.3 Quarter 3 (July): Certified Audit Reports & Digital Signatures
* **Scope & Sampling:** 100 sample signed audit PDF reports and digital signatures extracted from the isolated recovery vault (`gs://${PROJECT}-appraiso-recovery-vault-${ENV}/audit-reports/`).
* **Test Method:** Out-of-band retrieval from the WORM-locked vault to an isolated audit workstation.
* **Integrity Validation:** Cryptographic digital signature validation and PDF structure parse verification.
* **Target RTO:** `<= 8 Hours` (Baseline Measured: 25 Minutes).

### 2.4 Quarter 4 (October): Full End-to-End Disaster Recovery Simulation
* **Scope & Sampling:** Full-stack Appraiso platform rebuild (Terraform State + Secret Manager + Cloud SQL export + Cloud Run backend).
* **Test Method:** Provision a clean sandbox GCP project from Git IaC, import database dump, and deploy backend container.
* **Integrity Validation:** End-to-end smoke test executing dealer login, appraisal creation, and image retrieval.
* **Target RTO:** `<= 8 Hours` (Baseline Measured: 1 Hour 40 Minutes).

---

## 3. Strict Non-Destructive Testing Standards

To prevent test activities from ever endangering live business operations:
1. **Isolated Target Environments:** All database restores are performed to newly created clone instances on isolated private VPC IPs. **Never restore over an active production instance during testing.**
2. **Dedicated Test Buckets:** Restored media files are output to dedicated test buckets (`gs://${PROJECT}-appraiso-test-restore`) with automated 24-hour cleanup lifecycles.
3. **Data Masking in Non-Production:** When restoring customer PII (`dbo.DealerUsers`) to non-production environments for testing, automated sanitization scripts mask email and phone fields.

---

## 4. Special Architecture Note: Qdrant Vector DB Exclusion

* **Status:** **EXCLUDED / PAUSED FROM RECOVERY TESTING.**
* **Rationale:** Appraiso is actively transitioning away from the standalone Qdrant GCE VM to a managed cloud vector service (such as Google Vertex AI Vector Search).
* Recovery drills on the legacy VM persistent disk snapshots are paused during this architecture transition and will be re-established once the managed vector service is provisioned.

---

## 5. Technical Validation Criteria & Pass/Fail Standards

A recovery test is rated **PASSED** only when all four criteria are fulfilled:
1. **Restoration Success:** 100% of sampled objects or database tables restore without fatal I/O errors.
2. **Data Integrity:** Database integrity check (`DBCC CHECKDB`) returns 0 allocation and 0 consistency errors; file CRC32C/MD5 checksums match 100%.
3. **RTO Compliance:** The total time from test initiation to verification completion is less than the documented RTO target.
4. **Post-Test Teardown:** All temporary clone instances and testing buckets are destroyed to avoid unnecessary infrastructure costs.

---

## 6. Roles, Responsibilities & Annual Review Mandate

| Role | Operational Responsibilities |
| :--- | :--- |
| **Database Administrator (DBA)** | Leads Q1 Cloud SQL PITR clone drills; validates `DBCC CHECKDB` and table row counts. |
| **Platform Engineering Lead** | Maintains isolated testing Terraform templates; leads Q2 media and Q4 full-stack drills. |
| **Cloud Security Lead (Policy Owner)** | Oversees quarterly drill execution; verifies test records in [`QUARTERLY_RECOVERY_TEST_LOG.md`](./QUARTERLY_RECOVERY_TEST_LOG.md); signs off on compliance. |

### Annual Review Mandate
This policy and the [`DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv`](./DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv) must be formally reviewed every **12 months** and updated upon any significant architecture change.
