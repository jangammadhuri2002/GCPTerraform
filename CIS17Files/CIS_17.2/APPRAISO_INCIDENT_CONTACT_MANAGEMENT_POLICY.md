# Appraiso Incident Contact Management Policy
## POL-SEC-CIS-17.2 | CIS Controls v8 – Safeguard 17.2

| Field | Value |
|-------|-------|
| **Document ID** | POL-SEC-CIS-17.2 |
| **Title** | Incident Contact Management Policy |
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

This policy establishes the requirements for maintaining a **current, verified, and readily accessible list of contacts** for reporting and responding to security incidents affecting the Appraiso automotive vehicle appraisal SaaS platform.

This policy directly implements **CIS Controls v8, Safeguard 17.2 (IG1)**: *"Establish and maintain contact information for parties that need to be informed of security incidents. Contacts may include internal staff, insurance carriers, relevant government agencies, vendors, and ISAC partner organizations."*

---

## 2. Scope

This policy applies to:

- **All Appraiso GCP environments**: Production, QA, NPD, and core project
- **All Appraiso services**: Cloud Run (`appraiso-backend-api`), Cloud SQL (MS SQL Server), Cloud Storage, Firebase Authentication, Vertex AI, Document AI, Mailgun/Sinch, Qdrant Vector DB
- **All personnel** with incident response duties
- **All third-party vendors** providing services to Appraiso in scope of GCP operations
- **All regulatory bodies** with jurisdiction over Appraiso data and operations

---

## 3. Contact Categories and Minimum Requirements

### 3.1 Internal Contacts

Appraiso must maintain at minimum **four internal contacts** in the IR Contact Register:

| Category | Minimum Count | Required Role |
|----------|--------------|--------------|
| Cloud Security | 1 | Head of Cloud Security (Primary IR Lead) |
| DevOps / Infrastructure | 1 | Lead DevOps Engineer (Backup IR Lead) |
| Corporate Governance | 1 | MSXI Data Governance Officer |
| Legal / Compliance | 1 | MSXI Legal / Compliance Officer |

### 3.2 External Contacts

Appraiso must maintain at minimum **four external contacts** in the IR Contact Register:

| Category | Minimum Count | Required Contact |
|----------|--------------|----------------|
| Cloud Provider | 1 | Google Cloud Security + GCP Abuse Reporting |
| Managed Services | 1 | Per active third-party service (Firebase, Mailgun/Sinch) |
| National CSIRT | 1 | CERT-In (India) — mandatory for India data breach reporting |
| Cyber Insurance | 1 | Appraiso / MSXI cyber insurance liaison |

**Total minimum:** 8 contacts across internal and external categories.

---

## 4. Contact Information Requirements

Each contact entry in the register must include:

| Field | Requirement |
|-------|-------------|
| **Contact Name or Role** | Named individual or official role title |
| **Organization** | Company / government body name |
| **Primary Contact Method** | Email address or phone number (official channel) |
| **Secondary Contact Method** | Alternate channel (e.g., web portal, ticket system) |
| **Out-of-Band Method** | Secure/alternate channel usable if primary systems are compromised |
| **Priority Level** | P1 (immediate — within 1 hour), P2 (urgent — within 4 hours), P3 (standard — within 24 hours) |
| **Last Verified Date** | Date contact info was last verified as current |
| **Notes** | Jurisdiction, mandatory notification timeframes, special instructions |

---

## 5. Annual Verification Procedure

### 5.1 Verification Schedule

The Head of Cloud Security is responsible for initiating the annual verification of all contacts by **November 15 of each year** (to allow for the annual review record to be completed by November 30).

### 5.2 Verification Steps

1. **Internal contacts** — Send a verification email/message to each internal contact; confirm receipt and updated contact details.
2. **External vendor contacts** — Visit vendor security reporting pages; verify URLs, email addresses, and phone numbers are still active. Update any changed details.
3. **CERT-In** — Verify current CERT-In reporting portal URL and email address (`incident@cert-in.org.in`); confirm mandatory notification timeframes are still 6 hours under CERT-In 2022 directions.
4. **Cyber insurance** — Confirm policy number, coverage period, and liaison contact with MSXI Finance / Risk Management.
5. **Law enforcement** — Confirm local cybercrime reporting contacts (CBI cybercrime portal URL and phone for India).
6. **Update register** — Update all `Last_Verified_Date` fields in the Contact Register CSV.
7. **Sign annual review record** — Head of Cloud Security and MSXI Data Governance Officer sign the annual review.

### 5.3 Mid-Year Updates

The register must be updated within **30 days** of:
- Any vendor contract change, termination, or new vendor onboarding
- Any personnel change in a designated internal IR role
- Notification from any external contact that their details have changed
- Any merger, acquisition, or restructuring affecting Appraiso / MSXI contacts

---

## 6. Secure Storage of Contact Information

### 6.1 Repository Storage

The primary contact register is maintained in this compliance repository:
- **File:** `CIS_17_2_INCIDENT_CONTACT_REGISTER.csv`
- **Access Control:** Repository access is restricted to authorized Appraiso / MSXI personnel
- **Version Control:** All changes are tracked via Git commit history

### 6.2 Google Secret Manager

A current copy of the contact register must be maintained in **Google Secret Manager** to ensure accessibility when the repository may be unavailable during an active incident:

- **Secret:** `projects/newaiproject-510015/secrets/ir-incident-contacts`
- **Format:** JSON object with the same fields as the CSV register
- **Access:** Limited to Cloud Security Lead, Lead DevOps Engineer, and emergency break-glass procedure
- **Rotation:** Updated within 24 hours of any register change

### 6.3 Out-of-Band Storage

A printed or offline copy of **Priority Level P1 contacts only** must be maintained by the Head of Cloud Security and the Backup IR Lead in a secure, offline location (e.g., locked safe, encrypted offline drive), to be accessible in the event of a catastrophic GCP outage or ransomware attack that destroys cloud-hosted resources.

---

## 7. Contact Activation During Incidents

### 7.1 Notification Triggers

Contacts in the register must be notified according to the following triggers:

| Contact Category | Notification Trigger | Timeframe |
|-----------------|---------------------|-----------|
| Primary IR Lead (internal) | Any security event that meets Severity 1–3 criteria | Immediately |
| Backup IR Lead (internal) | Primary IR Lead unavailable or Severity 1 event | Within 1 hour |
| MSXI Governance | Severity 1 event or confirmed data breach | Within 4 hours |
| Legal / Compliance | Any event likely to trigger regulatory notification | Within 4 hours |
| GCP Support | GCP infrastructure events (IAM, Cloud SQL, Cloud Run) | Within 2 hours |
| CERT-In | Cyber incident affecting Indian users or data | Within **6 hours** (mandatory) |
| Cyber Insurance | Confirmed data breach or ransomware | Within 24 hours |
| Law Enforcement | Criminal activity (ransomware, extortion, nation-state) | Within 48 hours or as directed by Legal |

### 7.3 Automated Alert Dispatch & Teams Webhook Routing (Compliance-as-Code)

To guarantee that notifications are not dependent on manual human memory, Appraiso deploys real-time cloud alerting infrastructure coded in Terraform (`infra/incident_response_alerting.tf`). 

When any CIS benchmark violation, security anomaly, or platform spike occurs, Google Cloud Monitoring log-based metrics trigger automated dispatches to pre-configured channels:

| Violation / Threat Trigger | CIS Standard Violated | Automated Detection Source | Target Automated Channels |
| :--- | :--- | :--- | :--- |
| **IAM Key Generation Outside CI/CD** | **CIS 5.4** (Service Account Keys) | Log Metric: `google.iam.admin.v1.CreateServiceAccountKey` | **Primary IR Lead** + **Lead DevOps** + **MS Teams** (`#appraiso-cloud-incidents`) |
| **Public Storage Access (`allUsers`)** | **CIS 3.1 & 3.3** (Public Data Lock) | Log Metric: `storage.setIamPermissions` adding public roles | **Primary IR Lead** + **Lead DevOps** + **MS Teams** |
| **Audit Log Trail Deletion / Evasion** | **CIS 8.2 & 8.9** (Audit Logging) | Log Metric: `DeleteSink` / `UpdateSink` on compliance sinks | **Primary IR Lead** + **Lead DevOps** + **MS Teams** |
| **Mass Evidence Purge / Deletion Spike** | **CIS 11.1** (Data Integrity & PITR) | Log Metric: `storage.objects.delete` (>5 deletes/min) | **Primary IR Lead** + **Lead DevOps** + **MS Teams** |
| **Critical Malware / SCC Finding** | **CIS 7.1** (Vulnerability & Malware) | Security Command Center `CRITICAL` / `MALWARE` finding | **Primary IR Lead** + **Lead DevOps** + **MS Teams** |
| **Cloud Run Backend API 5xx Spike** | **CIS 17.2** (Platform Availability) | Cloud Run metric: `request_count` (5xx error rate > 10) | **Lead DevOps** + **Backend Developer** + **MS Teams** |

---

## 8. Policy Violations

Failure to maintain an up-to-date contact register, or failure to notify required contacts within defined timeframes during a declared incident, constitutes a policy violation subject to:

- Formal HR review
- Mandatory compliance training
- Potential regulatory sanctions (for CERT-In late notification)

---

## 9. Review Triggers

This policy must be reviewed:

| Trigger | Timeframe |
|---------|-----------|
| Scheduled annual review | November 2027 |
| New vendor or service onboarded | Within 30 days |
| Regulatory change (CERT-In, GDPR, IT Act) | Before effective date |
| Post-incident review finding | Within 15 business days |
| Personnel change in designated IR role | Within 30 days |

---

## 10. Related Documents

| Document | Location |
|----------|----------|
| CIS 17.1 — IR Personnel Designation | `../CIS_17.1/` |
| CIS 17.3 — Incident Response Process | `../CIS_17.3/` (future) |
| CIS 15 — Service Provider Management | `../CIS15Files/` |
| Appraiso Security Policy Master | _(MSXI intranet — link TBD)_ |

---

## 11. Document Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-11-18 | Head of Cloud Security | Initial baseline — CIS Controls v8 IG1 implementation |

**Approved by:** MSXI Data Governance Officer  
**Date:** November 18, 2026  
**Classification:** Internal – Restricted
