# Appraiso Incident Threshold and Classification Policy
## Policy ID: POL-SEC-CIS-17.9
**Classification:** Internal – Confidential  
**Version:** 1.0  
**Effective Date:** 2026-11-18  
**Next Review Date:** 2027-11-18  
**Document Owner:** Head of Cloud Security  
**Approved By:** MSXI Data Governance Officer  
**GCP Project Scope:** `newaiproject-510015` (PROD: `smart-audit-engine-prd`, QA: `smart-audit-engine-qa`, NPD: `smart-audit-engine-npd`)  
**CIS Control Reference:** CIS Controls v8 – Safeguard 17.9 (IG3)

---

## 1. Purpose and Scope

### 1.1 Purpose

This policy establishes Appraiso's formal security incident threshold and classification system. It defines **what constitutes a security incident**, **how incidents are classified by severity**, **who must be notified at each severity level**, and **when regulatory disclosure obligations are triggered**.

Threshold-based classification ensures that security operations teams, IR commanders, executives, and legal counsel have clear, consistent criteria for escalation — eliminating ambiguity during time-critical incidents involving Appraiso's GCP infrastructure, customer PII, and automotive appraisal data.

### 1.2 Scope

This policy applies to all:
- **GCP Infrastructure:** Projects `newaiproject-510015` (NPD/QA/PROD environments), all Compute Engine VMs, Cloud Run services, Cloud SQL instances, Cloud Storage buckets, Firestore collections, Pub/Sub topics, and networking components within Appraiso's GCP organization.
- **Application Services:** `appraiso-backend-api` (Cloud Run), Qdrant Vector DB VM (`qdrant-vm-prod`), Vertex AI model endpoints, Document AI processors, Firebase Authentication, Mailgun email relay.
- **Data Assets:** All data classified as Restricted (PII: `DealerUsers`, `Users`, `VehicleAppraisals` tables in `appraiso-mssql-prod`), Confidential, Internal, and Public per Appraiso's Data Classification Policy (POL-DATA-CLASS-01).
- **Infrastructure Pipeline:** GitHub Actions workflows in `SnehaMadhuriJangam/appraisoterraform`, Workload Identity Federation pool `appraiso-msxi-wif`, and all Terraform-managed resources.
- **Personnel:** All Appraiso engineering staff, contractors, MSXI personnel with GCP access, and third-party integrators.

---

## 2. Definitions

| Term | Definition |
|------|-----------|
| **Security Event** | Any observable occurrence in an information system that may be relevant to security. Not all events are incidents. |
| **Security Incident** | A security event (or series of events) that has or may have an adverse effect on Appraiso systems, data, or operations, confirmed to be non-routine. |
| **Incident Threshold** | The defined criteria that, when met or exceeded, trigger a formal incident classification at a specific severity tier. |
| **Severity Tier** | A standardized classification (Tier 0–3) assigned to each security incident based on scope, impact, and regulatory implication. |
| **IR Commander** | The Head of Cloud Security — the designated individual who leads Tier 2 and Tier 3 incident response operations. |
| **Restricted Data** | PII data classes requiring the highest protection: `DealerUsers` (name, email, role, dealer ID), `Users` (name, email, auth tokens), `VehicleAppraisals` (VIN, valuation data, financial information). |
| **WIF** | Workload Identity Federation — the GCP mechanism (`appraiso-msxi-wif` pool) allowing GitHub Actions to authenticate to GCP without static credentials. |

---

## 3. Four-Tier Severity Classification System

### 3.1 Classification Overview

```
Tier 0 ──► Event       No human escalation. Automated response only.
Tier 1 ──► Incident    IR Team activated. Documented and tracked.
Tier 2 ──► Significant IR Commander + MSXI Governance + GCP Support.
Tier 3 ──► Critical    Executive + Legal + Regulatory disclosure.
```

### 3.2 Tier 0 – Security Event / Alert

**Definition:** An automated detection that meets a known low-risk signature. No human escalation is required. Events are logged to Cloud Logging and reviewed during routine daily operations.

**Characteristics:**
- Contained to a single system or brief time window
- No data accessed or exfiltrated
- No privileged access obtained
- Consistent with known benign patterns (e.g., user error, automated tooling)

**Examples in Appraiso Environment:**

| Example | Asset | Detection Mechanism |
|---------|-------|-------------------|
| Failed login attempts < 10 within 5 minutes | Firebase Authentication (`appraiso-prod`) | Firebase Auth Logs → Cloud Logging |
| Routine DLP alert on dev/test environment bucket | `gs://appraiso-dev-uploads-*` | Cloud DLP inspection job |
| Dependabot low-severity CVE alert (CVSS < 4.0) | `SnehaMadhuriJangam/appraisoterraform` | GitHub Dependabot |
| Cloud Logging sink delivery retry < 3 attempts | `appraiso-audit-logs` BigQuery sink | Cloud Logging delivery metrics |
| Cloud Run cold start anomaly (single instance) | `appraiso-backend-api` | Cloud Monitoring latency alert |

**Required Actions:**
- Automated logging to `appraiso-sec-events` log bucket
- No JIRA ticket unless event escalates to Tier 1 within 24 hours
- Review included in weekly security operations report

**SLA:** Auto-resolved or escalated within 24 hours.

---

### 3.3 Tier 1 – Localized Incident

**Definition:** A confirmed security incident with contained scope, requiring activation of the IR Team, formal documentation, and investigation within defined SLAs.

**Characteristics:**
- Affects a single resource or bounded scope
- No confirmed PII access or exfiltration
- Potential policy violation or unauthorized activity without systemic impact
- May require patching, configuration remediation, or access revocation

**Examples in Appraiso Environment:**

| Example | Asset | Threshold Criteria | Detection Mechanism |
|---------|-------|-------------------|-------------------|
| Brute force login | Firebase Authentication | > 50 failed attempts in 10 minutes from single IP | Cloud Logging alert policy: `resource.type="identitytoolkit.googleapis.com"` |
| Unauthorized Cloud Run configuration change | `appraiso-backend-api` (Cloud Run, `us-central1`) | Config change by identity outside WIF pool `appraiso-msxi-wif` | Cloud Audit Logs: `run.googleapis.com/UpdateService` from non-approved SA |
| Medium-severity CVE in production image | `appraiso-backend-api` container | CVSS 4.0–6.9, confirmed exploitable, present in production image | Artifact Registry vulnerability scan report |
| Single Cloud SQL backup failure | `appraiso-mssql-prod` (MS SQL Server, `us-central1`) | Automated daily backup reports `FAILED` status | Cloud SQL Admin API: backup run status |
| Unexpected outbound connections from Qdrant VM | `qdrant-vm-prod` Compute Engine VM | > 100 unique external IPs on non-standard ports within 1 hour | VPC Flow Logs → Cloud Logging |
| Terraform state file manual modification | `gs://appraiso-terraform-state` | Write operation from non-WIF, non-approved service account | Cloud Storage Audit Logs: `storage.objects.create` |

**Required Actions:**
1. IR Team Lead (Lead DevOps Engineer) paged via PagerDuty within 30 minutes of detection
2. JIRA IR ticket opened with label `IR-TIER1` and severity `P2`
3. Containment action documented in ticket within 4 hours
4. Post-incident review completed within 72 hours
5. Lessons learned recorded in IR knowledge base

**SLA:** Initial response 4 hours; containment 24 hours; PIR 72 hours.

---

### 3.4 Tier 2 – Significant Incident

**Definition:** A security incident indicating systemic compromise potential, unauthorized access to Confidential-class assets, or significant business disruption requiring IR Commander authority and MSXI Governance notification.

**Characteristics:**
- Involves privileged access compromise (IAM, WIF, service accounts)
- Potential access to Confidential or Restricted data (not yet confirmed)
- Significant infrastructure impact (multiple services, environments)
- Requires GCP Security Team engagement

**Examples in Appraiso Environment:**

| Example | Asset | Threshold Criteria | Pre-escalation Flag |
|---------|-------|-------------------|-------------------|
| Unauthorized WIF token usage | `appraiso-msxi-wif` Workload Identity Pool | Token used from repository other than `SnehaMadhuriJangam/appraisoterraform` or unknown IP | Elevate to Tier 3 if Restricted data accessed |
| Cloud SQL query anomaly (exfiltration pattern) | `appraiso-mssql-prod` | > 10,000 rows SELECT in single query outside business hours (22:00–06:00 UTC) by service account | Elevate to Tier 3 if PII columns confirmed |
| Firebase Authentication bypass evidence | Firebase Auth (`appraiso-prod`) | Admin-role session created without MFA challenge or from unrecognized device fingerprint | Elevate to Tier 3 if admin data accessed |
| Qdrant Vector DB VM compromise | `qdrant-vm-prod` Compute Engine VM | Root-level process execution or SSH from unauthorized external IP | Elevate to Tier 3 if embedding data contains PII |
| Confirmed malware presence | Any GCP Compute Engine or Cloud Run workload | SCC threat finding category `MALWARE` confirmed true positive by IR team | Elevate to Tier 3 if data affected |
| Cloud Storage bucket ACL changed to public | `gs://appraiso-evidence-*`, `gs://appraiso-reports-*` | `allUsers` or `allAuthenticatedUsers` added to bucket IAM | Elevate to Tier 3 if Restricted data exposed |
| Mass unauthorized Mailgun relay | Mailgun API (via `appraiso-backend-api`) | > 500 emails dispatched to unsubscribed addresses within 1 hour | CAN-SPAM / GDPR-adjacent notification consideration |

**Required Actions:**
1. IR Commander (Head of Cloud Security) notified within 30 minutes
2. MSXI Data Governance Officer notified within 1 hour
3. GCP Security Team contacted via Google Cloud Support (P1 ticket) within 2 hours
4. JIRA IR ticket opened with label `IR-TIER2`, severity `P1`
5. Containment action completed within 8 hours
6. Executive status update provided within 12 hours
7. Formal post-incident report within 5 business days
8. MSXI Governance sign-off on remediation plan

**SLA:** Initial response 2 hours; containment 8 hours; exec update 12 hours.

---

### 3.5 Tier 3 – Critical Breach

**Definition:** Confirmed unauthorized access to or exfiltration of Restricted-class PII, full platform compromise, active ransomware, or any event triggering mandatory regulatory notification.

**Characteristics:**
- Confirmed unauthorized access to `DealerUsers`, `Users`, or `VehicleAppraisals` PII
- Full GCP project-level compromise (IAM Owner granted to external identity)
- Active ransomware or destructive malware on production systems
- Supply chain compromise affecting Terraform pipeline
- Event requiring GDPR-adjacent, TISAX, or state-level privacy law notification

**Examples in Appraiso Environment:**

| Example | Asset | Threshold Criteria | Regulatory Obligation |
|---------|-------|-------------------|--------------------|
| Confirmed PII exfiltration | `appraiso-mssql-prod`: `DealerUsers`, `Users`, `VehicleAppraisals` tables | Confirmed unauthorized SELECT/export of name, email, VIN, financial data | GDPR-adjacent 72-hr; TISAX SLA; CCPA if CA users |
| Full GCP project compromise | `newaiproject-510015` or any PROD/QA/NPD project | IAM Owner or Editor role granted to unrecognized external identity | Notify GCP Security + Legal immediately |
| Ransomware on Cloud SQL | `appraiso-mssql-prod` MS SQL Server | Database files encrypted; backup chain corrupted; ransom demand received | Business continuity; legal; regulatory |
| Vertex AI model poisoning at scale | Vertex AI endpoint (`appraiso-appraisal-model`) | Adversarial manipulation of model outputs confirmed systematic | Regulatory (jurisdiction-dependent); MSXI corporate |
| Supply chain compromise in Terraform | `SnehaMadhuriJangam/appraisoterraform` GitHub repo | Malicious commit merged and deployed to `smart-audit-engine-prd` | Legal review; potential regulatory if data affected |

**Required Actions:**
1. Immediate notification (within 1 hour of tier confirmation) to:
   - Appraiso CEO / CTO
   - MSXI Legal & Compliance
   - MSXI Data Governance Officer
   - Head of Cloud Security (IR Commander)
   - GCP Security Team / Google TAM (Critical Incident)
   - Cyber Insurance Carrier
2. JIRA IR ticket opened with label `IR-TIER3`, severity `P0` — CEO-visible
3. Business continuity plan activated if applicable
4. Regulatory notification filed within 72 hours (GDPR-adjacent / TISAX)
5. Forensic evidence preservation initiated immediately (do NOT wipe logs)
6. External forensic retainer engaged if internal IR capacity exceeded
7. Formal breach report within 10 business days

**SLA:** Notification within 1 hour; regulatory filing within 72 hours; breach report 10 business days.

---

## 4. Mandatory Notification Thresholds

### 4.1 MSXI Governance Notification

**Triggered at:** Tier 2 and above (any significant incident).  
**Contact:** MSXI Data Governance Officer via secure email + phone.  
**Required information:** Incident summary, affected assets, potential data impact, current containment status.

### 4.2 Legal and Compliance Notification

**Triggered at:**
- Tier 2: When Restricted PII is involved (even if not yet confirmed exfiltrated)
- Tier 3: All incidents unconditionally

**Contact:** MSXI Legal & Compliance via established incident notification channel.

### 4.3 GDPR-Adjacent Regulatory Notification

**Triggered at:** Tier 3, when EU-linked dealer or end-user PII is confirmed exposed.  
**Timeline:** Within **72 hours** of confirmed breach determination.  
**Filing Authority:** Relevant EU member state Data Protection Authority (DPA) per MSXI Legal guidance.  
**Contact Owner:** MSXI Legal & Compliance (Head of Cloud Security provides technical facts).

### 4.4 TISAX Notification

**Triggered at:** Tier 3, when vehicle appraisal data or dealer data with TISAX scope is exposed.  
**Timeline:** Per TISAX IS assessor contractual SLA (typically 72 hours).  
**Contact Owner:** Head of Cloud Security + MSXI Data Governance Officer.

### 4.5 GCP Security Team Engagement

**Triggered at:** Tier 2 and above.  
**Method:** Google Cloud Support P1 ticket + Google TAM escalation (if TAM-contracted).  
**Purpose:** Infrastructure-layer investigation, Cloud-side forensics support, shared responsibility incident response.

---

## 5. Classification Workflow and Decision Authority

### 5.1 Classification Authority

| Classification Decision | Authority |
|------------------------|-----------|
| Tier 0 → Tier 0 (confirmed benign) | Automated detection system |
| Tier 0 → Tier 1 escalation | IR Team Lead (Lead DevOps Engineer) |
| Tier 1 → Tier 2 escalation | IR Team Lead with IR Commander concurrence |
| Tier 2 → Tier 3 escalation | IR Commander (Head of Cloud Security) |
| Tier 3 de-escalation (if false positive) | IR Commander + MSXI Governance joint decision |

### 5.2 Downgrade Policy

An incident may be downgraded to a lower tier only when:
- Investigation confirms no data was accessed or exfiltrated
- Scope was more limited than initially assessed
- Root cause is confirmed benign (e.g., penetration test, authorized red team)
- Downgrade is documented in JIRA ticket with IR Commander sign-off

---

## 6. Training and Awareness

All personnel with incident response responsibilities must:
- Complete annual IR training covering threshold criteria and escalation procedures
- Participate in tabletop exercises simulating Tier 2 and Tier 3 scenarios (at least annually)
- Acknowledge this policy via electronic signature annually

---

## 7. Policy Exceptions

Exceptions to this policy require written approval from the Head of Cloud Security and MSXI Data Governance Officer. Exceptions are logged in the GRC tool and reviewed at the next annual review cycle.

---

## 8. Policy Violations

Failure to escalate an incident to its appropriate tier, or failure to meet mandatory notification SLAs, constitutes a policy violation subject to:
- Formal disciplinary action per MSXI HR policy
- Regulatory liability if regulatory notification SLA is missed
- Post-incident review finding documented in the IR report

---

## 9. Related Policies and Documents

| Document | Reference |
|---------|-----------|
| Incident Response Plan | POL-SEC-CIS-17.4 |
| Incident Response Team Roles | POL-SEC-CIS-17.2 |
| Incident Communication Plan | POL-SEC-CIS-17.5 |
| Data Classification Policy | POL-DATA-CLASS-01 |
| Business Continuity Plan | POL-BCP-01 |
| Appraiso Threshold Matrix | `CIS_17_9_INCIDENT_THRESHOLD_AND_CLASSIFICATION_MATRIX.csv` |

---

## 10. Annual Review Requirement

This policy shall be reviewed annually (next review: November 2027) or upon:
- Addition of a new Appraiso service, data type, or GCP project
- Change in MSXI corporate notification policies
- Regulatory change affecting GDPR-adjacent, TISAX, or applicable privacy law obligations
- Post-incident finding indicating threshold miscalibration

Review documented in `ANNUAL_REVIEW_RECORD.md` with dual sign-off.

---

*Policy ID: POL-SEC-CIS-17.9 | Version: 1.0 | Effective: 2026-11-18*  
*Owner: Head of Cloud Security | Appraiso Platform | GCP Project: `newaiproject-510015`*
