# Appraiso Incident Response Process Policy & Master Playbook
## Document ID: `POL-SEC-CIS-17.4`
**Organization:** Appraiso by MSX International (MSXI)  
**GCP Target Projects:** `newaiproject-510015` (NPD: `smart-audit-engine-npd` | QA: `smart-audit-engine-qa` | PROD: `smart-audit-engine-prd`)  
**Effective Date:** November 18, 2026  
**Review Cadence:** Annual (Next Review: November 2027)  
**Policy Owner:** Head of Cloud Security (Incident Commander)  
**Approver:** MSXI Data Governance Officer  
**Classification:** Internal — Security Sensitive Standard  
**CIS Control Scope:** CIS Controls v8 / v8.1 — **Safeguard 17.4 (IG2): Establish and Maintain an Incident Response Process**  

---

## 1. Purpose & Objectives

This policy establishes Appraiso's formal **Incident Response Process (IRP)**. It provides our cloud platform engineering team, security leads, and executive stakeholders with a structured, repeatable standard operating procedure to **prepare for, detect, contain, eradicate, recover from, and learn from** security incidents affecting Appraiso's Google Cloud Platform environment and automotive appraisal SaaS services.

This standard enforces the three core mandates of CIS Safeguard 17.4:
1. **Roles and Responsibilities:** High-level operational authority and technical coordination across the full lifecycle.
2. **Compliance Alignment:** Adherence to legal, regulatory, and contractual notification windows (CERT-In 2022 Directions, GDPR-adjacent requirements, India DPDP Act, and OEM TISAX AL3 agreements).
3. **Structured Communication Plan:** Standardized internal escalation paths and external client/partner notifications.

---

## 2. In-Scope Technical Architecture

This process governs all components of Appraiso's GCP ecosystem:
- **Serverless API Layer:** Cloud Run microservices (`appraiso-backend-api`).
- **Relational Data Layer:** Cloud SQL for Microsoft SQL Server (`appraiso-db`), storing dealer directories (`dbo.Dealers`) and user PII (`dbo.DealerUsers`).
- **Object Storage:** Google Cloud Storage evidence and signed report buckets (`gs://appraiso-*-evidence`, `audit_signed_bucket_*`).
- **Vector Intelligence:** Self-hosted Qdrant Vector Database VM (`qdrant-*-vm:6333`).
- **Identity & CI/CD Pipelines:** Google Cloud Identity, Firebase Authentication, Secret Manager, and Workload Identity Federation pool `appraiso-msxi-wif` connected to GitHub Actions (`SnehaMadhuriJangam/appraisoterraform`).

---

## 3. The 6-Phase Incident Response Lifecycle

Appraiso executes a standard **6-phase incident response lifecycle** aligned with NIST SP 800-61 Rev. 2 and ISO/IEC 27035:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    APPRAISO 6-PHASE INCIDENT LIFECYCLE                      │
├─────────────────┬───────────────────────────────────────────────────────────┤
│ Phase           │ Operational Objective & Core Actions                      │
├─────────────────┼───────────────────────────────────────────────────────────┤
│ 1. Preparation  │ Pre-deploy Terraform detection tripwires, locked audit    │
│                 │ sinks, IAM least-privilege, and out-of-band comms.        │
├─────────────────┼───────────────────────────────────────────────────────────┤
│ 2. Identification│ Triage automated Cloud Monitoring alerts or employee      │
│                 │ reports (<15 min SLA); classify severity (Tier 0–3).      │
├─────────────────┼───────────────────────────────────────────────────────────┤
│ 3. Containment  │ Stop attack propagation: disable compromised IAM keys,    │
│                 │ isolate VPC subnets, lock WIF pool, revoke active tokens. │
├─────────────────┼───────────────────────────────────────────────────────────┤
│ 4. Eradication  │ Remove threat actor artifacts: rotate Secret Manager keys,│
│                 │ delete rogue service accounts, deploy clean container.   │
├─────────────────┼───────────────────────────────────────────────────────────┤
│ 5. Recovery     │ Restore data integrity (Cloud SQL PITR, GCS Soft-Delete), │
│                 │ verify DBCC CHECKDB, run smoke tests before production cut│
├─────────────────┼───────────────────────────────────────────────────────────┤
│ 6. Lessons      │ Conduct blameless Post-Incident Review within 15 days;    │
│    Learned      │ update Terraform IaC to permanently prevent recurrence.   │
└─────────────────┴───────────────────────────────────────────────────────────┘
```

---

## 4. Phase-by-Phase Technical Standard Operating Procedures (SOP)

### 4.1 Phase 1: Preparation
- **Telemetry Baseline:** Cloud Audit Logging (`logging.googleapis.com`) is permanently enabled for all Data Access, Admin Activity, and System Events, streaming to an immutable 365-day compliance bucket (`infra/logging.tf`).
- **Automated Tripwires:** Real-time Cloud Monitoring log-based metrics actively monitor for rogue IAM key creation, public bucket permissions, audit sink deletion, and Cloud Run 5xx spikes (`infra/incident_response_alerting.tf`).
- **Access Readiness:** Primary and Backup Incident Commanders hold break-glass owner privileges and offline copies of the incident contact directory.

### 4.2 Phase 2: Identification & Triage (< 15 Minutes)
1. **Intake:** Triggered via automated Cloud Monitoring alert or human submission via Microsoft Teams `#appraiso-cloud-incidents` (using `INCIDENT_REPORT_SUBMISSION_TEMPLATE.md`).
2. **Initial Verification:** Incident Commander confirms whether the event is a false positive or an active security incident.
3. **Severity Assignment:** Classify into Tier 1 (Critical), Tier 2 (High), or Tier 3 (Medium) per `POL-SEC-CIS-17.9`.
4. **War Room Activation:** Incident Commander creates an incident response channel in Teams and assigns a unique Incident ID (`INC-YYYY-XXXX`).

### 4.3 Phase 3: Immediate Containment (< 1 Hour)
The primary objective of containment is to limit the blast radius without destroying forensic evidence:
- **Compromised IAM Service Account / Key:**
  ```powershell
  # Immediately disable service account to cut active API tokens
  gcloud iam service-accounts disable <SA_EMAIL> --project=newaiproject-510015
  ```
- **Compromised CI/CD / WIF Pool:**
  * Revoke active Workload Identity Federation provider bindings or temporarily disable provider `github-oidc` in pool `appraiso-msxi-wif`.
- **Compromised Cloud SQL Database:**
  * Revoke all public authorized networks (`0.0.0.0/0`); enforce Private Service Access (`private_network`) only.
- **Compromised Compute VM (Qdrant Vector DB):**
  * Create an immediate forensic disk snapshot:
    ```powershell
    gcloud compute disks snapshot <DISK_NAME> --snapshot-names=forensic-<INCIDENT_ID>-snap --zone=us-central1-a
    ```
  * Apply a network tag `isolate-quarantine` that denies all ingress/egress firewall traffic.

### 4.4 Phase 4: Eradication
- **Credential Rotation:** Rotate all secrets in Google Secret Manager (`mailgun-api-key`, database passwords, JWT signing tokens).
- **Rogue Principal Removal:** Delete unauthorized IAM keys and revoke temporary role grants.
- **Container Hygiene:** Redeploy clean, immutable container image digests from Artifact Registry via Terraform / GitHub Actions pipeline.

### 4.5 Phase 5: Recovery & Pre-Production Cutover (Connecting to CIS 11)
- **Database Restoration:** If Cloud SQL data was corrupted or encrypted by ransomware:
  1. Clone instance to a new clean target using Point-in-Time Recovery (PITR) to a known-clean timestamp:
     ```powershell
     gcloud sql instances clone appraiso-sql-prod appraiso-sql-recovery --point-in-time="<TIMESTAMP_UTC>"
     ```
  2. Run integrity verification checks (`DBCC CHECKDB`) and validate table row counts.
  3. Re-point Cloud Run backend database connection strings via Secret Manager.
- **Storage Restoration:** Restore deleted or overwritten appraisal evidence photos using GCS 7-day Soft Delete recovery (`gcloud storage restore`).
- **Smoke Testing:** Execute synthetic end-to-end appraisal workflow tests before reopening dealership traffic.

### 4.6 Phase 6: Lessons Learned & Post-Incident Review (Connecting to CIS 17.8)
- Within **15 business days** of incident resolution, the Incident Commander leads a blameless post-mortem meeting.
- Produces a formal Post-Incident Review (PIR) report detailing:
  * Executive Summary & Incident Timeline
  * Root Cause Analysis (5-Why methodology)
  * Preventative Action Items (assigned in Jira with due dates)
  * Terraform infrastructure updates to permanently mitigate the exploit vector.

---

## 5. Compliance & Statutory Notification Requirements

| Regulatory / Contractual Framework | In-Scope Data / Event Trigger | Mandatory Reporting Window | Notification Authority |
| :--- | :--- | :--- | :--- |
| **CERT-In (India CSIRT Directions 2022)** | Cyber security incidents affecting Indian infrastructure, unauthorized access, ransomware | **Mandatory within 6 hours** of discovery | `incident@cert-in.org.in` / Phone: `1800-11-4949` |
| **GDPR-Adjacent (MSXI European Operations)** | Personal data breach exposing EU-domiciled dealership or customer PII | **Mandatory within 72 hours** of becoming aware | Lead Supervisory Authority (via MSXI Legal Counsel) |
| **India DPDP Act (2023)** | Breach of digital personal data of Indian data principals | **Without delay / as prescribed** | Data Protection Board of India + Data Principals |
| **TISAX AL3 / Automotive OEM Contracts** | Compromise of confidential OEM appraisal valuation matrices or prototype data | **Per customer SLA (<24–48 hours)** | OEM Security Office / MSXI Governance Officer |
| **Cyber Insurance Policy** | Confirmed data breach, ransomware, or extortion threat | **Within 24 hours** | Corporate Insurance Carrier 24/7 Hotline |

---

## 6. Communication Framework & Escalation Tree

```
[Incident Detected]
       │
       ▼
[Incident Commander (Head of Cloud Security)] <──> [Deputy Commander (Lead DevOps)]
       │
       ├─────────────────────────────────────────┐
       ▼                                         ▼
[Technical Response Team]             [Enterprise Governance]
(DevOps, Backend Dev, Cloud Ops)      (MSXI Data Governance Officer)
       │                                         │
       ▼                                         ▼
[Containment & Recovery]              [Legal Counsel & Executive Board]
                                                 │
                                                 ▼
                                      [External Notifications]
                                      (CERT-In, Clients, Insurance)
```

- **Internal Technical Comms:** Microsoft Teams `#appraiso-cloud-incidents` war room.
- **Executive Comms:** Managed exclusively by the Incident Commander and MSXI Governance Officer.
- **External Client / Media Comms:** Only authorized MSXI Corporate Communications spokespersons may release statements. Engineers are strictly forbidden from discussing active incidents externally.

---

## 7. Annual Review & Maintenance Mandate

In strict compliance with CIS Safeguard 17.4:
- This policy and its execution playbooks must be **formally reviewed and updated at least annually**.
- An immediate review is triggered upon:
  * Major architectural modifications (e.g. multi-region expansion, new database engine).
  * Significant post-incident review findings or tabletop exercise gap analyses.
  * Changes to statutory reporting regulations.
- All reviews are formally recorded in [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md).
