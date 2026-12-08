# Appraiso Incident Response Roles and Responsibilities Policy
## Document ID: POL-SEC-CIS-17.5
### CIS Controls v8 — Safeguard 17.5: Assign Key Roles and Responsibilities (IG2)

---

| Field | Value |
|-------|-------|
| **Document ID** | POL-SEC-CIS-17.5 |
| **Version** | 1.0 |
| **Status** | ACTIVE |
| **Classification** | INTERNAL — CONFIDENTIAL |
| **Effective Date** | November 18, 2026 |
| **Review Cycle** | Annual |
| **Next Review** | November 2027 |
| **Document Owner** | Head of Cloud Security |
| **Approved By** | MSXI Data Governance Officer |
| **GCP Project Scope** | `newaiproject-510015` (NPD), `smart-audit-engine-npd`, `smart-audit-engine-qa`, `smart-audit-engine-prd` |
| **GitHub Repository** | `SnehaMadhuriJangam/appraisoterraform` |

---

## 1. Purpose

This policy formally designates the individuals, titles, and departments responsible for executing Appraiso's Incident Response (IR) Plan. It satisfies **CIS Controls v8 Safeguard 17.5** by ensuring that every key IR function is assigned to a named role *prior* to any incident occurring, that backup assignments exist, and that cross-functional participation from Legal, HR, Communications, and MSXI corporate governance is institutionalized.

The effectiveness of an incident response depends entirely on people knowing their role *before* the incident starts. This policy eliminates ambiguity under pressure.

---

## 2. Scope

This policy applies to:

- All security incidents affecting Appraiso GCP environments (`newaiproject-510015`, NPD, QA, PROD)
- All incidents involving Appraiso-managed data: vehicle appraisal records, dealer PII, AI/ML model outputs, authentication data (Firebase Auth), and financial valuations
- All Appraiso production services: Cloud Run (`appraiso-backend-api`), Cloud SQL (MS SQL Server), Cloud Storage, Vertex AI, Document AI, Qdrant Vector DB
- All personnel (MSXI employees, contractors, and third-party partners) with access to Appraiso systems
- Incidents arising through any attack vector including: ransomware, data exfiltration, insider threat, supply chain compromise, and cloud misconfiguration

---

## 3. Definitions

| Term | Definition |
|------|-----------|
| **Incident Commander (IC)** | The individual with final decision-making authority during an incident |
| **RACI** | Responsible, Accountable, Consulted, Informed — the assignment framework |
| **P1–P4 Severity** | Priority 1 (critical/data breach) through Priority 4 (low/informational) |
| **Out-of-Band (OOB)** | Communications channels outside of primary corporate infrastructure |
| **TISAX** | Trusted Information Security Assessment Exchange (automotive industry standard) |
| **PITR** | Point-In-Time Recovery — Cloud SQL backup restoration capability |
| **WIF** | Workload Identity Federation — `appraiso-msxi-wif` pool (GitHub OIDC → GCP) |

---

## 4. Incident Response Role Assignments

### 4.1 Role 1: Incident Commander (IC)

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-001 |
| **Title** | Head of Cloud Security |
| **Department** | Appraiso Security / MSXI |
| **Classification** | Primary |
| **Authority Level** | Executive — Full IR authority |

**Responsibilities:**
- Declare incident severity level (P1–P4) and formally open the incident
- Activate the Appraiso Incident Response Team per this policy
- Chair the incident bridge/war room for P1 and P2 incidents
- Approve all containment and eradication actions
- Authorize emergency IAM policy modifications on `newaiproject-510015` and production environments
- Approve all external communications before release
- Determine when systems are safe to return to production (recovery sign-off)
- Own the post-incident review and lessons-learned report

**Escalation Path:** MSXI Group CISO → MSXI VP of Engineering

**Backup:** Lead DevOps Engineer (Technical Lead assumes IC duties if Head of Cloud Security is unavailable)

---

### 4.2 Role 2: Technical Lead

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-002 |
| **Title** | Lead DevOps Engineer |
| **Department** | Appraiso Engineering / DevOps |
| **Classification** | Primary |
| **Authority Level** | Technical — GCP and infrastructure decisions |

**Responsibilities:**
- Assess incident scope across all GCP services:
  - Cloud Run: `appraiso-backend-api` service logs, revision traffic, service suspension
  - Cloud SQL: MS SQL Server audit logs, connection anomalies
  - Cloud Storage: bucket access logs, object versioning review
  - Vertex AI, Document AI: API access logs, model endpoint monitoring
  - Qdrant Vector DB: connection audit and data integrity
- Execute technical containment playbooks (network isolation, IAM lockdown)
- Revoke or restrict Workload Identity Federation pool (`appraiso-msxi-wif`) if GitHub OIDC is compromised
- Collect and preserve forensic evidence: GCP Cloud Audit Logs, VPC Flow Logs, Cloud Armor logs
- Lead eradication steps: clean deployment of patched code via GitHub Actions CI/CD
- Provide technical briefings to IC and MSXI Governance Liaison

**Backup:** Senior Backend Engineer / Cloud Infrastructure Lead

---

### 4.3 Role 3: Communications Lead

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-003 |
| **Title** | MSXI Communications / PR Representative |
| **Department** | MSXI Corporate Communications |
| **Classification** | Primary |
| **Authority Level** | Communications — Sole authorized external spokesperson |

**Responsibilities:**
- Draft all external communications: dealer notifications, OEM partner updates, press statements
- All external communications require IC approval before release
- Monitor media, social media, and third-party reporting of the incident
- Manage internal all-hands communications to Appraiso/MSXI staff
- Coordinate regulatory disclosure language with Legal/Compliance Lead
- Maintain a timestamped public incident communications log
- Provide status update cadence (every 4 hours for P1, every 8 hours for P2)

**Backup:** MSXI Marketing Director

**Key Restriction:** No other Appraiso or MSXI employee may make external statements about an active incident without explicit IC approval and Communications Lead coordination.

---

### 4.4 Role 4: Legal / Compliance Lead

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-004 |
| **Title** | MSXI Legal Counsel |
| **Department** | MSXI Legal & Compliance |
| **Classification** | Primary |
| **Authority Level** | Legal — Regulatory obligation decisions |

**Responsibilities:**
- Determine applicable breach notification obligations:
  - **GDPR:** 72-hour notification to supervisory authority if EU personal data is involved
  - **CCPA/CPRA:** Expedient notification if California resident data is affected
  - **State breach notification laws:** Notify per applicable jurisdiction timelines
- Issue legal hold instructions for all GCP audit logs, Cloud SQL backups, and GitHub Actions logs
- Review all external communications and regulatory filings for legal exposure
- Advise IC on law enforcement engagement (FBI, local authorities)
- Document the regulatory compliance timeline and submission records
- Engage cyber insurance carrier and outside breach counsel as appropriate

**Backup:** MSXI Deputy General Counsel

---

### 4.5 Role 5: HR Lead

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-005 |
| **Title** | MSXI Human Resources |
| **Department** | MSXI Human Resources |
| **Classification** | Primary |
| **Authority Level** | HR — Workforce-related incident authority |

**Responsibilities:**
- Coordinate insider threat investigations in partnership with Technical Lead and Legal Lead
- Ensure immediate access revocation for suspected malicious insiders (IAM, GitHub, Firebase Admin)
- Manage employee communications during security events to prevent panic or information leakage
- Advise on disciplinary action following confirmed malicious insider activity
- Coordinate with Legal Lead on employee rights and investigation procedures
- Provide staff wellbeing support and mental health resources during extended P1 responses

**Backup:** MSXI HR Business Partner

---

### 4.6 Role 6: MSXI Governance Liaison

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-006 |
| **Title** | MSXI Data Governance Officer (DGO) |
| **Department** | MSXI Corporate Governance |
| **Classification** | Primary |
| **Authority Level** | Governance — Parent-company reporting authority |

**Responsibilities:**
- Report all P1 and P2 incidents to MSXI corporate governance within 4 hours of IC declaration
- Track TISAX and ISO 27001 compliance implications throughout incident lifecycle
- Maintain cross-business-unit data lineage documentation (which data was affected, whose data, geographic scope)
- Coordinate with MSXI Group CISO if incident affects multiple MSXI business units
- Ensure Appraiso incident records are preserved for TISAX assessment evidence
- Approve inclusion of incident in quarterly MSXI Security Board reporting

**Backup:** MSXI Deputy DGO / MSXI Group CISO office

---

### 4.7 Role 7: Cloud Infrastructure Lead

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-007 |
| **Title** | Platform Engineer (Terraform / GCP Infrastructure) |
| **Department** | Appraiso Engineering / Platform |
| **Classification** | Primary |
| **Authority Level** | Infrastructure — Terraform and GCP resource authority |

**Responsibilities:**
- Execute Terraform-driven infrastructure containment changes for `smart-audit-engine-prd`
- Isolate affected GCP resources using VPC firewall rules and Cloud Armor policy updates
- Lock down Cloud Storage buckets as directed by IC:
  - `gs://appraiso-evidence-prd-*` — ensure bucket lock is active
  - `gs://appraiso-backups-prd-*` — ensure no delete access during investigation
  - `gs://appraiso-sql-backups-prd` — read-only during investigation
- Coordinate Cloud Run revision rollback or service suspension for `appraiso-backend-api`
- Validate that GCP infrastructure state matches approved Terraform baseline post-recovery
- Manage Workload Identity Federation pool configuration during GitHub OIDC incidents

**Backup:** Secondary Platform Engineer / Lead DevOps Engineer

---

### 4.8 Role 8: Database Recovery Lead

| Attribute | Detail |
|-----------|--------|
| **Role ID** | IR-ROLE-008 |
| **Title** | Database Administrator (DBA) |
| **Department** | Appraiso Engineering / Data |
| **Classification** | Primary |
| **Authority Level** | Database — Cloud SQL recovery decisions |

**Responsibilities:**
- Assess Cloud SQL MS SQL Server impact: data corruption, unauthorized access, potential exfiltration
- Initiate Point-In-Time Recovery (PITR) if data integrity is confirmed compromised — coordinate with IC for recovery time objective
- Analyze Cloud SQL audit logs for unauthorized query activity, schema changes, or data export operations
- Coordinate encrypted backup restoration from `gs://appraiso-sql-backups-prd`
- Confirm data integrity and row-level completeness post-recovery before IC approves system return to production
- Provide SQL Server audit log extracts to Legal Lead for legal hold compliance

**Backup:** Senior Backend Engineer

---

## 5. Backup Assignment Policy

- Every primary role MUST have a designated backup identified
- Backups must be contactable 24/7 via out-of-band channels defined in POL-SEC-CIS-17.6
- Backup personnel must receive the same IR training as primary role holders
- If both primary and backup are unavailable, IC designates an acting role holder at incident declaration time
- Backup assignments are reviewed and updated at every annual IR policy review

---

## 6. Training Requirements

| Role | Required Training | Frequency |
|------|-----------------|-----------|
| All IR Team Members | Appraiso IR Plan overview and role orientation | Annual |
| Incident Commander | Advanced incident command, tabletop exercise facilitation | Annual |
| Technical Lead | GCP incident response, forensics preservation, IAM emergency procedures | Annual |
| Legal/Compliance Lead | Data breach notification law, regulatory compliance for cloud incidents | Annual |
| All Roles | Tabletop exercise participation | Annual (minimum) |

Training completion is recorded in the `ANNUAL_REVIEW_RECORD.md` for this control.

---

## 7. Activation Procedure

When an incident is declared, the IC activates roles using the following sequence:

1. **Immediate (0–15 min):** IC + Technical Lead + Cloud Infrastructure Lead activated
2. **Within 30 min (P1/P2):** Legal Lead + MSXI Governance Liaison notified
3. **As needed:** Communications Lead activated when external notification is anticipated
4. **As needed:** HR Lead activated when insider threat is suspected
5. **Throughout:** Database Recovery Lead activated when Cloud SQL impact is identified

---

## 8. Compliance and Enforcement

- Failure to respond to IR activation within defined SLAs will be escalated to MSXI HR and the individual's manager
- Role holders who have not completed annual IR training will not be listed as primary role holders
- This policy is binding on all Appraiso and MSXI personnel with IR assignments

---

## 9. Document Approval

| Role | Name/Title | Signature | Date |
|------|-----------|-----------|------|
| **Document Owner** | Head of Cloud Security | _________________ | November 18, 2026 |
| **Approved By** | MSXI Data Governance Officer | _________________ | November 18, 2026 |
| **Acknowledged By** | Lead DevOps Engineer | _________________ | November 18, 2026 |
| **Acknowledged By** | MSXI Legal Counsel | _________________ | November 18, 2026 |

---

## 10. Revision History

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 1.0 | November 18, 2026 | Head of Cloud Security | Initial baseline — CIS 17.5 IG2 compliance |

---

*POL-SEC-CIS-17.5 | INTERNAL CONFIDENTIAL | © 2026 MSX International / Appraiso. All rights reserved.*
