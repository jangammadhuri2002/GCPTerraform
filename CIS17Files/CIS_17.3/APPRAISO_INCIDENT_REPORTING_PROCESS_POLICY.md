# Appraiso Incident Reporting Process Policy
## Document ID: `POL-SEC-CIS-17.3`
**Organization:** Appraiso by MSX International (MSXI)  
**GCP Project:** `newaiproject-510015` (NPD: `smart-audit-engine-npd` | QA: `smart-audit-engine-qa` | PROD: `smart-audit-engine-prd`)  
**Effective Date:** November 18, 2026  
**Review Cycle:** Annual  
**Policy Owner:** Head of Cloud Security  
**Approver:** MSXI Data Governance Officer  
**Classification:** Internal — Security Sensitive  
**CIS Control:** 17.3 (IG1) — Establish and Maintain an Enterprise Process for Reporting Incidents  

---

## 1. Purpose

This policy establishes the **mandatory process** by which all Appraiso workforce members (employees, contractors, and third-party vendors with access to Appraiso systems) report actual or suspected cybersecurity incidents affecting Appraiso GCP infrastructure, application services, and data assets.

Appraiso operates a vehicle appraisal SaaS platform on Google Cloud Platform serving automotive OEM clients. The platform processes **Restricted PII** (vehicle owner personal data, appraisal records, financial assessments) and operates under obligations arising from GDPR-adjacent frameworks, the India Digital Personal Data Protection (DPDP) Act, and TISAX information security requirements. Timely incident reporting is therefore both a **security imperative** and a **legal obligation**.

---

## 2. Scope

This policy applies to:

- All workforce members accessing Appraiso GCP environments (`newaiproject-510015`, NPD, QA, PROD projects)
- All Appraiso managed services: Cloud Run (`appraiso-backend-api`), Cloud SQL (MS SQL Server), Cloud Storage (evidence buckets `gs://appraiso-*-evidence`), Firebase Authentication, Qdrant Vector DB, Vertex AI, Document AI, Mailgun relay, GCP Secret Manager
- Workload Identity Federation pool `appraiso-msxi-wif` and all associated GitHub Actions CI/CD pipelines (`SnehaMadhuriJangam/appraisoterraform`)
- All infrastructure-as-code (Terraform) changes affecting GCP resources
- Third-party integrations: Mailgun, Qdrant (self-hosted VM), external OEM data partners

---

## 3. Definitions

| Term | Definition |
|------|-----------|
| **Security Incident** | Any actual or suspected event that compromises the confidentiality, integrity, or availability of Appraiso systems or data |
| **Reportable Security Event** | A specific observable indicator meeting the threshold defined in Section 4 |
| **IR Lead** | Head of Cloud Security, designated Incident Response Lead for Appraiso |
| **MSXI DGO** | MSXI Data Governance Officer — mandatory escalation contact for PII incidents |
| **Restricted PII** | Vehicle owner personal data, appraisal financial records, biometric data (if applicable) |
| **WIF** | Workload Identity Federation — OIDC-based authentication for GitHub Actions to GCP |
| **PITR** | Point-In-Time Recovery — Cloud SQL backup capability used in recovery phase |

---

## 4. Reportable Security Events — Appraiso Specific

All workforce members **must report** the following event types. When in doubt, **always report**; there is no penalty for a good-faith false positive report.

### 4.1 Critical Reportable Events (Tier 1 — Report Immediately, < 1 Hour)

#### 4.1.1 Unauthorized GCP Console or API Access
- **Description:** Any login, API call, or resource access in GCP projects (`newaiproject-510015`, NPD, QA, PROD) by an identity not recognized as an authorized Appraiso principal
- **Indicators:** IAM audit log entries from unknown service accounts; GCP Console access from unrecognized IP geolocation; failed authentication attempts exceeding 5 within 10 minutes
- **Asset Involved:** GCP IAM, Cloud Console, all GCP projects

#### 4.1.2 Cloud SQL PII Data Export Anomaly
- **Description:** Any bulk data extraction from the Appraiso Cloud SQL MS SQL Server instance using tools or methods inconsistent with normal application behavior
- **Indicators:** `bcp.exe` execution, `BULK INSERT` or `OPENROWSET` from unexpected principals; large `SELECT *` queries against PII tables from non-application service accounts; `mysqldump` or equivalent from non-DBA identities
- **Asset Involved:** Cloud SQL MS SQL Server (`appraiso-db`), all environments

#### 4.1.3 Firebase Authentication Brute Force or Token Theft
- **Description:** Automated credential stuffing, brute-force login attempts, or anomalous OAuth token issuance against the Appraiso Firebase Auth tenant
- **Indicators:** >50 failed authentication attempts per minute for a single user UID; successful authentication from an IP not matching the user's historical pattern; anomalous `custom token` or `refresh token` issuance volume
- **Asset Involved:** Firebase Auth (Appraiso user authentication service)

#### 4.1.4 Malware or Compromise of Qdrant Vector DB VM
- **Description:** Any indication that the Qdrant self-hosted VM (NPD, QA, or PRD) has been compromised by malware, ransomware, or unauthorized remote access
- **Indicators:** Unusual CPU/memory/disk I/O spikes inconsistent with normal vector indexing; encrypted file extensions on data volumes; unexpected outbound network connections to known C2 IP ranges; SSH login from unauthorized keys
- **Asset Involved:** Qdrant Vector DB VM (all environments)

#### 4.1.5 Workload Identity Federation (WIF) Token Abuse or Exfiltration
- **Description:** Any unauthorized use, replay, or exfiltration of OIDC tokens issued through the Appraiso Workload Identity pool `appraiso-msxi-wif`
- **Indicators:** GitHub Actions OIDC tokens used outside of the `SnehaMadhuriJangam/appraisoterraform` repository context; WIF token exchanged from an IP address not belonging to GitHub Actions infrastructure; `projects/newaiproject-510015/locations/global/workloadIdentityPools/appraiso-msxi-wif` token exchange audit log anomaly
- **Asset Involved:** Workload Identity Pool `appraiso-msxi-wif`, GitHub Actions CI/CD

#### 4.1.6 Secret Manager Unauthorized Access
- **Description:** Any access to GCP Secret Manager secrets by a principal not authorized under the Appraiso IAM policy
- **Indicators:** `secretmanager.versions.access` permission exercised by an unknown service account or user; secrets accessed outside of normal Cloud Run deployment windows; rotation failures accompanied by access attempts
- **Asset Involved:** GCP Secret Manager (`projects/newaiproject-510015/secrets/*`) — includes DB credentials, API keys, Mailgun keys, Vertex AI credentials

### 4.2 High Reportable Events (Tier 2 — Report within 4 Hours)

#### 4.2.1 Cloud Run Service Disruption
- **Description:** Unplanned service outage or severe degradation of the `appraiso-backend-api` Cloud Run service
- **Indicators:** HTTP 5xx error rate >5% for >5 minutes; container crash-loop restart count >3 within 10 minutes; Cloud Run instance count drops to zero unexpectedly
- **Asset Involved:** `appraiso-backend-api` Cloud Run service (all environments)

#### 4.2.2 GCS Evidence Bucket Deletion or Unauthorized Modification
- **Description:** Deletion of or tampering with Appraiso evidence buckets used for compliance documentation
- **Indicators:** `storage.buckets.delete` or `storage.objects.delete` operations on `gs://appraiso-*-evidence` by non-authorized principals; bucket ACL changes; retention policy removal attempts
- **Asset Involved:** GCS evidence buckets (`gs://appraiso-npd-evidence`, `gs://appraiso-qa-evidence`, `gs://appraiso-prd-evidence`)

#### 4.2.3 DLP Policy Violation
- **Description:** Cloud DLP inspection detecting PII or sensitive data in a non-designated storage location
- **Indicators:** DLP findings alert from Cloud Security Command Center; PII detected in `gs://` buckets not designated for PII storage; Restricted PII found in Cloud Logging output
- **Asset Involved:** Cloud DLP, all GCS buckets, Cloud Logging

#### 4.2.4 Secret Manager Rotation Failure
- **Description:** Automated secret rotation job failure that could leave stale credentials in use
- **Indicators:** Cloud Scheduler job for secret rotation reports failure; Secret Manager rotation Cloud Function error; secret version expiry exceeded
- **Asset Involved:** GCP Secret Manager, Cloud Scheduler, Cloud Functions

### 4.3 Medium Reportable Events (Tier 3 — Report within 24 Hours)

| Event | Indicator | Asset |
|-------|-----------|-------|
| Phishing targeting Appraiso staff | Reported suspicious email with Appraiso branding | MSXI email, Microsoft 365 |
| Suspicious Vertex AI / Document AI usage | Unexpected model invocation pattern or cost spike | Vertex AI, Document AI |
| Mailgun relay abuse | Unexpected outbound email volume exceeding daily baseline by >200% | Mailgun relay |
| Terraform state file exposure | `terraform.tfstate` or `.tfvars` with secrets found in public location | GitHub, Cloud Storage |
| IAM privilege escalation attempt | `setIamPolicy` called on project-level by non-authorized principal | GCP IAM |

---

## 5. Reporting Channels

### 5.1 Primary Channel — Microsoft Teams
- **Channel:** `#security-incidents` (Appraiso MSXI Teams workspace)
- **Purpose:** All Tier 1 (Critical) and Tier 2 (High) incidents
- **Who monitors:** IR Lead, Lead DevOps Engineer, MSXI DGO (escalation)
- **Response SLA:** IR Lead acknowledges within **15 minutes** during business hours; **30 minutes** out-of-hours (on-call)
- **How to use:** Copy `templates/INCIDENT_REPORT_SUBMISSION_TEMPLATE.md`, fill in fields, paste as message, tag `@IR-Lead`

### 5.2 Backup Channel — Email
- **Address:** `security@appraiso.msxi.com`
- **Purpose:** When Teams is unavailable; all Tier 3 (Medium) incidents; formal audit trail
- **Response SLA:** IR Lead acknowledges within **2 hours**
- **Note:** All Teams incident reports must also be emailed for permanent record-keeping

### 5.3 Emergency Channel — Direct Escalation
- **Use when:** Teams and email are compromised; active ransomware; life-safety concern
- **Step 1:** Call IR Lead (Head of Cloud Security) — number maintained in MSXI HR emergency contacts
- **Step 2:** If unreachable within 10 minutes, call MSXI Data Governance Officer
- **Step 3:** If both unreachable, escalate to MSXI CISO / VP Technology

### 5.4 External Reporting (Regulatory)
- **GDPR/DPDP Act incidents:** MSXI Legal must file with relevant Supervisory Authority within **72 hours** of confirmed breach affecting personal data
- **TISAX incidents:** TISAX Assessment Body notified per TISAX ISA breach notification SLA
- **Law enforcement:** At MSXI Legal's discretion for criminal activity (unauthorized access, ransomware)

---

## 6. Reporting Timeframes Summary

| Severity Level | Trigger Condition | Report By | Escalation Target | Regulatory Clock |
|---------------|-------------------|-----------|------------------|-----------------|
| **Critical (Tier 1)** | Active breach / confirmed exfiltration | < 1 hour of detection | IR Lead + MSXI DGO immediately | 72-hour GDPR clock starts |
| **High (Tier 2)** | Unauthorized access / service disruption | < 4 hours of detection | IR Lead within SLA | MSXI DGO notified if PII involved |
| **Medium (Tier 3)** | Suspicious activity / policy violation | < 24 hours of detection | IR Lead at next standup | Per MSXI Legal assessment |
| **Low** | Informational anomaly / false positive | < 72 hours | JIRA Security board entry | N/A |

---

## 7. Mandatory Reporting to MSXI Data Governance Officer

The following incident types require **mandatory escalation** to the MSXI Data Governance Officer regardless of containment status or apparent impact:

1. Any incident involving **Restricted PII** (vehicle owner personal data, appraisal financial records)
2. Any incident affecting data subjects who are **EU-domiciled** (GDPR-adjacent obligations)
3. Any incident affecting data subjects who are **India-domiciled** (DPDP Act obligations)
4. Any incident impacting Appraiso's **TISAX certification scope** (automotive OEM confidential data)
5. Any incident involving **Secret Manager** credentials that may have been used by an unauthorized party
6. Any incident where **Cloud SQL data was accessed or copied** by an unauthorized principal

MSXI DGO must be notified **within 2 hours** of IR Lead confirmation for all above categories.

---

## 8. Non-Retaliation

No workforce member will face retaliation, penalty, or adverse employment action for reporting a suspected security incident in good faith. This applies even if the report is ultimately determined to be a false positive. Suppression of incident reports is a **terminable offense** under MSXI HR policy.

---

## 9. Training and Awareness

| Activity | Frequency | Delivery Method | Tracking |
|----------|-----------|----------------|---------|
| Incident reporting awareness (new hire) | At onboarding | MSXI LMS module | Completion record in HR |
| Annual reporting process refresher | Annually | MSXI LMS module | Completion record in HR |
| Tabletop exercise (reporting scenario) | Annually (minimum) | Live facilitation by IR Lead | Exercise report archived in this folder |
| Quick reference card distribution | At policy updates | SharePoint + Teams pin | Version record |

---

## 10. Policy Compliance and Violations

Failure to report a known or suspected security incident within the timeframes defined in Section 6 constitutes a **policy violation** subject to disciplinary action under MSXI HR Policy Section 12 (Security Violations). Intentional suppression of incident information is treated as gross misconduct.

---

## 11. Document Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | November 18, 2026 | Head of Cloud Security | Initial baseline — Cycle 1 |

**Annual Review Due:** November 2027  
**Next Review Approver:** MSXI Data Governance Officer  
**Storage Location:** `d:\appraiso-demo\CIS17Files\CIS_17.3\` (master); GCS `gs://appraiso-prd-evidence/cis17/`

---

*POL-SEC-CIS-17.3 | Appraiso MSXI | Confidential — Internal Use Only*
