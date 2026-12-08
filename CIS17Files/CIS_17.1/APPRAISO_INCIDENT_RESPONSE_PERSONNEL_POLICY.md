# Appraiso Incident Response Personnel Designation Policy
## POL-SEC-CIS-17.1 | CIS Controls v8 – Safeguard 17.1

| Field | Value |
|-------|-------|
| **Document ID** | POL-SEC-CIS-17.1 |
| **Title** | Incident Response Personnel Designation Policy |
| **Version** | 1.0 |
| **Status** | APPROVED & ACTIVE |
| **Classification** | Internal – Restricted |
| **Effective Date** | November 18, 2026 |
| **Next Review Date** | November 18, 2027 |
| **Owner** | Head of Cloud Security |
| **Approved By** | MSXI Data Governance Officer |
| **GCP Projects in Scope** | `newaiproject-510015`, `smart-audit-engine-npd`, `smart-audit-engine-qa`, `smart-audit-engine-prd` |

---

## 1. Purpose

This policy establishes the designation of **primary and backup incident response personnel** for Appraiso (an MSX International product). It ensures that at all times, named, reachable role positions are accountable for managing security incidents affecting the Appraiso automotive vehicle appraisal SaaS platform, its GCP infrastructure, and associated data assets.

This policy directly implements **CIS Controls v8, Safeguard 17.1 (IG1)**: *"Designate one key person, and at least one backup, who will manage the enterprise's incident handling process."*

---

## 2. Scope

This policy applies to:

- **All GCP environments**: Production (`smart-audit-engine-prd`), QA (`smart-audit-engine-qa`), NPD (`smart-audit-engine-npd`), and the core project (`newaiproject-510015`)
- **All Appraiso services**: Cloud Run (`appraiso-backend-api`), Cloud SQL (MS SQL Server), Cloud Storage (evidence and document buckets), Firebase Authentication, Qdrant Vector DB, Vertex AI, Document AI, Mailgun email delivery
- **All data classifications**: Vehicle appraisal records, customer PII, authentication tokens, AI model artifacts
- **All personnel**: Appraiso / MSXI staff with administrative or operational roles in GCP resources
- **CI/CD pipeline**: GitHub Actions workflows using Workload Identity Federation pool `appraiso-msxi-wif`

---

## 3. Designated Incident Response Personnel & Operational Boundaries

### 3.1 Primary Incident Response Lead

| Attribute | Value |
|-----------|-------|
| **Role** | Primary Incident Response Lead (Incident Commander) |
| **Title** | Head of Cloud Security / Cloud Security Engineering Lead |
| **Designation Basis** | Functional Role Position (Not bound to individual names to ensure business continuity) |
| **GCP Access** | Owner / Security Admin on all in-scope projects |
| **Authority & Responsibilities** | Sole authority to declare incidents; lead technical triage; direct containment and network isolation; coordinate with GCP Enterprise Support; authorize emergency IAM changes; manage post-incident reviews; coordinate mandatory regulatory notifications |

The Primary IR Lead must be reachable within **1 hour** during business hours and **4 hours** during non-business hours for Severity 1 (Critical) incidents.

### 3.2 Backup Incident Response Lead

| Attribute | Value |
|-----------|-------|
| **Role** | Backup Incident Response Lead (Deputy Incident Commander) |
| **Title** | Lead DevOps / Platform Engineer |
| **Designation Basis** | Functional Role Position |
| **Responsibilities** | Assumes all Primary IR Lead duties when the Primary is unavailable; manages Workload Identity Federation (`appraiso-msxi-wif`) emergency revocation; oversees Cloud Storage evidence preservation; escalates to MSXI Legal and Executive Leadership |

The Backup IR Lead must be reachable within **2 hours** during business hours and **6 hours** during non-business hours for Severity 1 incidents.

### 3.3 Supporting IR Roles

The following supporting roles are designated and documented in the **IR Personnel Register** (`CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv`):

| Role Title | Operational Responsibility |
|------------|----------------------------|
| **Client Business Project Lead** | Upstream dealership account coordination, commercial impact assessment, client validation |
| **DevOps Technical Lead** | Infrastructure remediation: Cloud Run redeployment, Terraform rollback, database failover |
| **Lead Database Administrator** | Cloud SQL Point-in-Time Recovery (PITR), data corruption checks (`DBCC CHECKDB`) |
| **IR Communications Lead** | Customer communications, stakeholder status updates, official notification letters |
| **Legal / Compliance Contact** | Statutory reporting compliance (CERT-In, DPDP Act, GDPR), law enforcement liaison |
| **MSXI Governance Liaison** | Executive escalation, parent company risk reporting, cyber insurance activation |
| **External IR Vendor Liaison** | Contracted third-party oversight (Accountability retained internally per §6) |

### 3.4 Shared Operational Custody & Demarcation

Appraiso enforces a strict **Operational Demarcation Boundary** between the Upstream Client Business Operations and the Cloud Engineering Team:

1. **Client Business Project Lead (Upstream Domain):**
   - **Custody:** Dealership accounts, user profile inquiries, business workflow validation, and customer relationship management.
   - **Staffing Model:** Staffed dynamically on the client side. Handled autonomously without engaging cloud engineering unless the underlying cloud infrastructure is impaired.
2. **Cloud Engineering & Security Team (Platform & Infrastructure Domain):**
   - **Custody:** Direct technical custody of Google Cloud Platform projects (`newaiproject-510015`, NPD, QA, PROD), Cloud Run microservices, Cloud SQL (SQL Server), Cloud Storage buckets, Qdrant Vector DB, Secret Manager, Terraform IaC, and Workload Identity Federation (WIF).
   - **Responsibility:** If an issue involves infrastructure outages, API 500s, data corruption, or compromised credentials, **it is dependent on our cloud team**, and we lead technical containment, investigation, and recovery.

### 3.5 Industry Standard Incident Taxonomy (NIST SP 800-61 & ENISA)

To eliminate ambiguity and align with global cybersecurity frameworks (NIST SP 800-61 Rev. 2 / ENISA Reference Incident Classification Taxonomy), all Appraiso incidents must be categorized under recognized threat vectors and operational impact areas:

| Incident Category (Standard Taxonomy) | Technical Scope in Appraiso GCP Architecture | Primary Custody & Handlers | Escalation Channel |
| :--- | :--- | :--- | :--- |
| **1. Identity & Access Abuse** *(NIST: Improper Usage)* | Compromised IAM keys, rogue GitHub Actions WIF impersonation, unauthorized Secret Manager reads | **Cloud Security Lead** + DevOps Lead | **MS Teams Security Channel** + P1 Cloud Monitoring webhook |
| **2. Data Compromise & Privacy Breach** *(NIST: Information Impact)* | Unauthorized export of dealership PII (`dbo.DealerUsers`), mass deletion of appraisal media in GCS | **Joint Command:** Cloud Security Lead (Technical) + Legal / Governance | **24/7 Emergency Hotline** + Dedicated Incident Bridge |
| **3. System Intrusion & Malicious Code** *(NIST: Web / Malicious)* | Qdrant VM root compromise, malicious reverse shell, container image tampering in Artifact Registry | **Cloud Security Lead** + DevOps Lead | **MS Teams Security Channel** + Cloud SCC alerts |
| **4. Service Availability & Disruption** *(NIST: Attrition / DoS)* | Cloud Run backend API HTTP 500/503 errors, Cloud SQL connection pool exhaustion, regional network latency | **Cloud Engineering Team** (DevOps Lead) | **MS Teams Channel** (`#appraiso-cloud-ops`) or Email |
| **5. Supply Chain & Upstream Dependency** *(ENISA: Third-Party)* | Google Cloud regional outage, GitHub Enterprise incident, Mailgun transactional email failure | **Cloud Engineering Team** (Joint with Client Lead) | **MS Teams Channel** + Vendor Status Dashboards |
| **6. User Operations & Functional Support** *(Client Business Domain)* | Dealership user password resets, portal navigation assistance, appraisal report calculation queries | **Client Business Project Lead Team** (Client side) | Client Dealer Support / Portal (No cloud engineering needed) |

---

## 4. Contact Information Management

### 4.1 Documentation Requirements

All designated IR personnel must have the following contact information documented in the IR Personnel Register:

- **Primary contact method** (corporate mobile or secure messaging)
- **Secondary contact method** (email or alternate phone)
- **Out-of-band contact method** (personal mobile, encrypted messaging app)
- **Escalation path** if primary and backup are both unavailable

### 4.2 Annual Verification

Contact information must be verified:

1. **Annually** — no later than the anniversary of the last verification date
2. **Within 30 days** of any personnel change (departure, role change, or new hire into a designated role)
3. **Within 72 hours** of a declared incident — the IR lead must confirm all contact details are current before closing the incident record

### 4.3 Secure Storage

The IR Personnel Register is maintained in:
- **This repository** (`CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv`) under Git access controls
- **Google Secret Manager** (`projects/newaiproject-510015/secrets/ir-personnel-contacts`) for runtime access during incidents when repository access may be impaired

---

## 5. Activation Criteria

The Primary IR Lead (or Backup if unavailable) must be notified and assumes the incident commander role when any of the following occur in Appraiso GCP environments:

| Trigger | Examples |
|---------|---------|
| **Data breach or suspected exfiltration** | Unusual Cloud Storage access, Cloud SQL data export, IAM token theft |
| **Unauthorized access** | Compromised Firebase Auth credentials, service account key exposure, Workload Identity Federation misconfiguration |
| **Service disruption (Severity 1–2)** | Cloud Run (`appraiso-backend-api`) outage affecting production customers |
| **Ransomware / destructive attack** | Cloud Storage bucket deletion, Cloud SQL database corruption |
| **Regulatory trigger** | Any event likely to require GDPR/PDPA breach notification within 72 hours |
| **Supply chain compromise** | Malicious container image, compromised GitHub Actions workflow, Terraform plan manipulation |

---

## 6. Third-Party / Vendor IR Coordination

Appraiso currently manages incident response using an **internal team only** (no external IR retainer is active). However, the following policy applies in all cases:

### 6.1 Internal Oversight Requirement

If an external IR vendor (e.g., a forensics firm, managed detection and response provider, or legal counsel with IR capability) is engaged at any time, an **internal Appraiso employee — at minimum the Head of Cloud Security — must retain official IR lead accountability**. No incident may be fully delegated to an external party without an internal named owner.

### 6.2 Vendor Coordination Protocol

For vendor-managed components, the following contacts are pre-established:

| Vendor / Service | Coordination Channel | Scope |
|-----------------|---------------------|-------|
| **Google Cloud Platform** | GCP Support case + GCP Security abuse form | Infrastructure, IAM, Cloud SQL, Cloud Run |
| **Firebase / Google Identity** | Firebase Support + GCP abuse reporting | Authentication incidents, Firebase project compromise |
| **Mailgun / Sinch** | Mailgun Security Team contact | Email delivery abuse, API key compromise |
| **Qdrant** | Qdrant support (self-managed instance on GCP) | Vector DB data integrity |

### 6.3 Escalation to MSXI

All Severity 1 incidents and any incident involving potential data breach must be escalated to the **MSXI Data Governance Officer** within 4 hours of declaration, regardless of technical containment status.

---

## 7. Policy Violations

Failure to maintain current, accurate IR personnel designations, or failure to respond within defined time windows during a declared incident, constitutes a policy violation subject to:

- Formal HR review
- Mandatory remediation training
- Temporary suspension of privileged GCP access pending review

---

## 8. Review Triggers

This policy must be reviewed:

| Trigger | Timeframe |
|---------|-----------|
| Scheduled annual review | November 2027 |
| Personnel change in a designated IR role | Within 30 days |
| Post-incident review finding | Within 15 business days of incident closure |
| Material change to Appraiso GCP architecture | Within 60 days |
| New regulatory requirement | Before effective date of regulation |

---

## 9. Related Documents

| Document | Location |
|----------|----------|
| CIS 17.2 — Incident Contact Register | `../CIS_17.2/` |
| CIS 17.3 — Incident Response Process | `../CIS_17.3/` (future) |
| CIS 15 — Service Provider Management | `../CIS15Files/` |
| Appraiso Security Policy Master | _(MSXI intranet — link TBD)_ |
| GCP IAM Emergency Access Runbook | _(GCP Console / Runbook repo)_ |

---

## 10. Document Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-11-18 | Head of Cloud Security | Initial baseline — CIS Controls v8 IG1 implementation |

**Approved by:** MSXI Data Governance Officer  
**Date:** November 18, 2026  
**Classification:** Internal – Restricted
