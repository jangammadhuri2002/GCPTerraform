# Appraiso Enterprise Data Recovery Process Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 11.1 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-11.1` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard |
| **Effective Date** | November 12, 2026 |
| **Next Review Date** | November 12, 2027 (Annual Review Cadence) |
| **Document Owner** | Head of Cloud Security & Platform Engineering |
| **Target Scope** | All Appraiso GCP Environments (`newaiproject-510015`, NPD `smart-audit-engine-npd`, QA `smart-audit-engine-qa`, PROD `smart-audit-engine-prd`) |

---

## 1. Purpose & Objective

This policy establishes and maintains Appraiso's formal **Data Recovery Process** in compliance with **CIS Critical Security Control 11 (Safeguard 11.1 — Establish and Maintain a Data Recovery Process, IG1)**.

It ensures that all in-scope Appraiso databases, vehicle/dealership audit media, AI vector indexes, runtime secrets, and infrastructure configurations can be restored to a **pre-incident, trusted state** following accidental deletion, corruption, cloud zone outage, or cyber incident (including ransomware).

This standard governs the four mandatory CIS 11.1 pillars:
1. **Scope of Data Recovery Activities** (explicit in-scope vs. rebuild-only assets).
2. **Recovery Prioritization** (tiered restoration order with defined RTO and RPO targets).
3. **Security of Backup & Recovery Data** (encryption, access isolation, immutability, and pre-restore integrity validation).
4. **Annual Review & Change Management** (mandatory annual review and architecture-change triggers).

---

## 2. Scope of Data Recovery Activities

### 2.1 In-Scope Persistent & Business-Critical Assets
* **Relational Databases (Cloud SQL — Microsoft SQL Server, Private VPC IP):**
  * `dbo.DealerUsers`, `dbo.Users` (`DC-02` — Dealership Users PII)
  * `dbo.Dealers`, `dbo.DealerDetails` (`DC-03`, `DC-18` — Dealer Master Directory)
  * `dbo.AppraisalJobs`, `dbo.Jobs` (`DC-04` — Appraisal Metadata & Jobs)
  * `dbo.AIAnalysisDetails` (`DC-07` — AI Damage Findings & Severity Details)
  * `dbo.AuditorStaff` (`DC-22` — Auditor Staff Directory PII)
  * `dbo.Markets`, `dbo.LanguageCodes` (`DC-06` — Markets & Localization)
* **Vehicle & Dealership Audit Media Buckets (Google Cloud Storage):**
  * Appraisal evidence media: `gs://${PROJECT}-appraiso-evidence-${ENV}`, `smart-audit-multimedia-dev`, `smart-audit-multimedia-qa`, `smart-audit-multimedia-prod` (`DC-01`)
  * Action-item evidence media: `action-item-narratives`, `action-item-narratives-qa` (`DC-01`)
  * Pre-audit document zone files: `pre_audit_document_zone_files`, `pre_audit_document_zone_files_qa` (`DC-01`)
* **Certified Reports & Program Reference Documents (Google Cloud Storage):**
  * Signed audit PDF reports & digital signatures: `audit_signed_bucket`, `audit_signed_bucket_qa`, `audit_signed_bucket_prd` (`DC-09`)
  * Audit report exports & logos: `smart-audit-report`, `smart-audit-report-qa`, `smart-audit-report-prod`, `appraiso_audit_reports`, `appraiso_audit_reports_qa` (`DC-09`)
  * OEM & program guided reference documents: `appraiso_dev_reference_documents`, `appraiso_qa_reference_documents`, `daf_documents*`, `ford_italy_documents*`, `volvo_documents*` (`DC-21` / Program Docs)
* **AI Vector Search & Database Backup Repositories:**
  * Qdrant Vector DB (`qdrant-${ENV}-vm:6333`, `DC-05`) and GCS Qdrant backup buckets (`npdqdrant-backup`, `qa_qdrantbackupfiles`, `prod-qdrant-backup`)
  * SQL export/backup buckets (`r1appraisosql`, `smart-audit-dev-sql-backup-files`, `smart-audit-qa-sqlfiles-export`, `smart-audit-prod-sql-backup-bucket`)
* **Secrets, State & Infrastructure-as-Code:**
  * Google Secret Manager (`projects/${PROJECT}/secrets/appraiso-*`, `DC-08`)
  * Terraform remote state bucket (`gs://${PROJECT}-tfstate`, `DC-11`)
  * GitHub repository (`SnehaMadhuriJangam/appraisoterraform`, `IAC-01`)
* **Supporting / Short-Term Operational Buckets:**
  * Quarantine upload staging (`gs://${PROJECT}-appraiso-quarantine-${ENV}`, `DC-12` — 7-day soft-delete within 30-day lifecycle)
  * Static OEM logos (`gs://${PROJECT}-appraiso-static-assets-${ENV}`, `DC-21`)

### 2.2 Out-of-Scope / Rebuild-Only Assets
* **Stateless Cloud Run Containers (`appraiso-backend-api`, `APP-01`):** Ephemeral serverless runtime; recovered by redeploying immutable container digests from Artifact Registry via Terraform / GitHub Actions WIF rather than VM/disk backup.
* **Cloud Audit & Telemetry Logs (`DC-10` / `_Required` / `_Default`):** Protected and retained separately under **CIS Control 8 (`POL-SEC-CIS-8.1`)** with 400-day immutable `_Required` bucket locking and SecOps archival sinks.
* **Transient Staging / Scratch Buckets (`testnew*`, `cloudbuild`, `run-sources-*`):** Non-authoritative build artifacts regenerated automatically by CI/CD pipelines.

---

## 3. Recovery Prioritization (Tiered RTO / RPO & Restore Sequence)

During any major outage, accidental mass deletion, or security incident, engineering **must restore assets in strict tier order (Tier 0 -> Tier 1 -> Tier 2 -> Tier 3)** so identity, secrets, and network boundaries are trusted before application and data layers come online.

| Recovery Tier | Restore Order | In-Scope Appraiso Assets | Target RTO | Target RPO | Primary Recovery Mechanism |
| :--- | :---: | :--- | :---: | :---: | :--- |
| **Tier 0: Foundation & Access** | **1** | Secret Manager (`DC-08`), Terraform State (`DC-11`), GitHub IaC & WIF (`IAC-01`) | **<= 1 Hour** | **0 (Versioned / Git)** | GCS versioned `tfstate` restore, Secret Manager active/prior version restore, `terraform apply` from verified Git commit |
| **Tier 1: Mission-Critical Core Data** | **2** | Cloud SQL MS SQL (`DC-02, 03, 04, 06, 07, 18, 22`) | **<= 4 Hours** | **<= 15 Minutes (PITR)** | Cloud SQL 7-day Point-in-Time Recovery (PITR) or 30-day daily automated backup into clean private VPC instance |
| **Tier 1: Application Runtime** | **3** | Cloud Run Backend API (`APP-01`) | **<= 2 Hours** *(post-Tier 0/1)* | **0 (Stateless IaC)** | Redeploy verified container digest via GitHub Actions WIF + Terraform |
| **Tier 2: High-Priority Evidence & Reports** | **4** | Evidence Media (`DC-01`), Signed Audit Reports (`DC-09`), Pre-Audit & Action-Item Media | **<= 8 Hours** | **<= 24 Hours** *(0 for versioned objects)* | GCS Object Versioning restore, 7-day Soft Delete recovery, or isolated backup copy sync (CIS 11.4) |
| **Tier 2: AI Vector Search** | **5** | Qdrant Vector DB (`DC-05`) & Qdrant GCS Backup Buckets | **<= 8 Hours** | **<= 24 Hours** | GCE Persistent Disk snapshot restore + Qdrant collection snapshot restore from `*-qdrant-backup` |
| **Tier 3: Supporting & Program Docs** | **6** | OEM Guided Docs (`daf_*`, `ford_italy_*`, `volvo_*`, `*_reference_documents`), Static Logos (`DC-21`), Quarantine (`DC-12`) | **<= 24 Hours** | **<= 24–72 Hours** | GCS versioning/soft-delete recovery or re-sync from authoritative OEM / Git source |

> **Best-Practice Note:** Cloud SQL PITR (`<= 15 min` RPO) and GCS Object Versioning + 7-day Soft Delete (`0` object-version RPO on overwrite/delete) are already built into Appraiso's Terraform architecture ([`infra/sql.tf`](../../infra/sql.tf) and [`infra/storage.tf`](../../infra/storage.tf)).

---

## 4. Security of Backup & Recovery Data

To satisfy **CIS 11.1** (and establish the guardrails enforced in **CIS 11.3 & 11.4**), all backup and recovery assets must enforce security controls **equivalent to or stronger than production**:

1. **Encryption at Rest & in Transit:**
   * All Cloud SQL backups, PITR transaction logs, GCS object versions, GCE snapshots, and backup buckets use **AES-256** encryption (Google-managed keys / Cloud HSM, with CMEK optional for stricter OEM contracts).
   * All backup and restore traffic travels over Google's encrypted private backbone / TLS 1.2+ (`ssl_mode = "ENCRYPTED_ONLY"` on Cloud SQL).
2. **Public Access Lockdown:**
   * Every backup and recovery GCS bucket must enforce `uniform_bucket_level_access = true` and `public_access_prevention = "enforced"`.
3. **Separation of Duties & Least Privilege:**
   * Runtime service accounts (`appraiso-backend-${ENV}`) hold only `roles/storage.objectViewer` / `roles/storage.objectCreator` and `roles/secretmanager.secretAccessor`. They must **never** be granted `roles/storage.admin`, `roles/cloudsql.admin`, or snapshot/backup deletion permissions.
4. **Tamper & Accidental Deletion Protection:**
   * **Cloud SQL:** `deletion_protection = true` enforced in Terraform.
   * **Cloud Storage:** `versioning { enabled = true }` and `soft_delete_policy { retention_duration_seconds = 604800 }` (7-day recovery window) enforced on critical buckets.
   * **Isolated Recovery Instance (CIS 11.4):** Critical production backups (`audit_signed_bucket_prd`, SQL exports, Qdrant backups) are scheduled for cross-project or retention-locked isolated storage so compromised workload credentials cannot purge recovery points.
5. **Clean-State Verification Before Production Cutover:**
   * Following any security incident, responders must verify that the chosen restore timestamp **predates the initial compromise**, validate database integrity (`DBCC CHECKDB`), and restore into an isolated verification target before routing production traffic.

---

## 5. Emergency Recovery Execution Runbook (Quick Reference)

1. **Triage & Containment:** Freeze compromised IAM principals/WIF tokens; determine exact "last known clean timestamp" from Cloud Logging (`CIS 8`).
2. **Tier 0 Restore (Foundation):**
   * Verify/restore Terraform state object version in `gs://${PROJECT}-tfstate` if needed.
   * Verify Secret Manager versions (`gcloud secrets versions list <SECRET>`).
3. **Tier 1 Restore (Cloud SQL PITR to New Clean Instance):**
   * Restore to a timestamp prior to incident/corruption using `gcloud sql instances clone <SOURCE_INSTANCE> <RESTORE_INSTANCE> --point-in-time=<RFC3339_TIMESTAMP>` (non-destructive clone first; validate row counts and `DBCC CHECKDB` before cutover).
4. **Tier 1 Restore (Cloud Run):**
   * Redeploy known-good container digest via GitHub Actions WIF / Terraform.
5. **Tier 2 Restore (GCS & Qdrant):**
   * Restore overwritten/deleted GCS objects via object versioning or `gcloud storage restore` (soft-deleted objects).
   * Restore Qdrant GCE disk from clean snapshot and/or restore Qdrant collection snapshot from `*-qdrant-backup`.
6. **Post-Incident Validation:** Run smoke tests, update [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) with lessons learned.

---

## 6. Roles, Responsibilities & Annual Review Mandate

| Role | Responsibilities |
| :--- | :--- |
| **Cloud Security Lead (Policy Owner)** | Owns `POL-SEC-CIS-11.1`; approves exceptions; oversees backup security controls and annual sign-off. |
| **Platform / DevOps Engineering** | Maintains Terraform backup baselines (`infra/sql.tf`, `infra/storage.tf`), snapshot schedules, and IaC recovery pipelines. |
| **Database Admin / Data Owner** | Monitors Cloud SQL daily backup/PITR health and leads database recovery verification drills. |
| **Incident Response Lead** | Activates recovery tier sequence during incidents and enforces clean-state validation before cutover. |

### Review & Update Triggers
* **Mandatory Annual Review:** Every **12 months** (recorded in [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md)).
* **Change-Triggered Updates:** New database/vector engine, new OEM program bucket tier, multi-region expansion, SLA/RTO change, or any finding from quarterly recovery testing (CIS 11.5).
