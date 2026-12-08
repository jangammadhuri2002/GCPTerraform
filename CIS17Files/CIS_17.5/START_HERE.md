# CIS 17.5 — Assign Key Roles and Responsibilities
## START HERE: Master Implementation & Auditor Guide
### Appraiso (MSXI) | GCP Project: `newaiproject-510015`
**Effective Date:** November 18, 2026 | **Policy ID:** POL-SEC-CIS-17.5 | **IG Level:** IG2

---

## 1. Control Summary

| Attribute | Value |
|-----------|-------|
| CIS Control | 17 — Incident Response Management |
| Safeguard | 17.5 — Assign Key Roles and Responsibilities |
| IG Level | IG2 |
| Asset Type | People / Process |
| Security Function | Respond |
| Owner | Head of Cloud Security |
| Implementation Status | **COMPLIANT — Baseline Established Nov 18, 2026** |

**What this control requires:** Every person who has a designated role during a security incident must be identified, trained, and documented *before* an incident occurs. Roles must span beyond IT to include Legal, HR, Communications, and parent-company governance functions.

---

## 2. Why This Matters for Appraiso

Appraiso is an automotive vehicle appraisal SaaS platform storing dealer PII, vehicle financial records, and AI model outputs on Google Cloud Platform. A security incident affecting `newaiproject-510015` (or the NPD/QA/PROD environments) may simultaneously trigger:

- **Regulatory obligations** — GDPR/CCPA breach notifications (Legal Lead)
- **Dealer & OEM partner communications** — External stakeholder updates (Communications Lead)
- **MSXI parent-company reporting** — TISAX / ISO 27001 governance obligations (MSXI Data Governance Officer)
- **Insider threat response** — HR involvement for workforce-related incidents
- **GCP technical containment** — Cloud Run, Cloud SQL PITR, IAM revocation (Technical Lead / Cloud Infrastructure Lead)

Without clearly defined roles, responders duplicate effort, miss obligations, and lose critical response time.

---

## 3. Incident Response Team Structure

```
┌──────────────────────────────────────────────────────────────────────┐
│                    APPRAISO INCIDENT RESPONSE TEAM                   │
│                                                                      │
│  ┌─────────────────────────────────┐                                 │
│  │   INCIDENT COMMANDER (IC)       │  Head of Cloud Security         │
│  │   Overall authority & decisions │  (Primary Decision Maker)       │
│  └─────────────┬───────────────────┘                                 │
│                │                                                     │
│    ┌───────────┼─────────────┬──────────────┬────────────────┐       │
│    ▼           ▼             ▼              ▼                ▼       │
│ Technical   Comms Lead   Legal/Comp.    HR Lead       MSXI Gov.      │
│  Lead       (MSXI PR)    Lead (Legal)   (MSXI HR)     Liaison        │
│ (DevOps)                                              (DGO)          │
│    │                                                                 │
│    ├── Cloud Infra Lead (Platform Engineer)                          │
│    └── Database Recovery Lead (DBA)                                  │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 4. Role Descriptions

### 4.1 Incident Commander (IC)
- **Assigned To:** Head of Cloud Security
- **Authority:** Final decision-making authority on containment, eradication, recovery, and external disclosure
- **Key Responsibilities:**
  - Declare incident severity (P1–P4) and open the incident bridge
  - Coordinate all IR team leads
  - Approve all external communications
  - Authorize emergency IAM changes (`gcloud projects remove-iam-policy-binding`)
  - Sign off on post-incident review and lessons learned report
- **Escalation:** MSXI CISO / VP Engineering

### 4.2 Technical Lead
- **Assigned To:** Lead DevOps Engineer
- **Authority:** Technical containment and eradication decisions within GCP
- **Key Responsibilities:**
  - Assess impact scope across GCP services (Cloud Run `appraiso-backend-api`, Cloud SQL, Cloud Storage, Vertex AI, Qdrant)
  - Execute containment playbooks (network isolation, IAM lockdown, Cloud Run service suspension)
  - Lead forensic evidence collection (GCP audit logs, VPC Flow Logs, Cloud Armor logs)
  - Coordinate Workload Identity Federation revocation (`appraiso-msxi-wif` pool)
  - Drive eradication steps and validate clean recovery state

### 4.3 Communications Lead
- **Assigned To:** MSXI Communications / PR Team
- **Authority:** Sole authorized spokesperson for external statements
- **Key Responsibilities:**
  - Draft dealer/OEM partner notifications with IC approval
  - Manage press inquiries and social media monitoring
  - Coordinate with Legal Lead on regulatory disclosure language
  - Maintain a public incident communications log
  - Provide status updates to internal stakeholders on agreed cadence

### 4.4 Legal / Compliance Lead
- **Assigned To:** MSXI Legal Counsel
- **Authority:** Regulatory obligation determination
- **Key Responsibilities:**
  - Assess breach notification obligations (GDPR 72-hour, CCPA, state breach laws)
  - Issue legal hold instructions for GCP audit logs and Cloud SQL backups
  - Review all external communications for legal exposure
  - Advise on law enforcement engagement
  - Document regulatory timeline and submission records

### 4.5 HR Lead
- **Assigned To:** MSXI Human Resources
- **Authority:** Workforce-related incident actions
- **Key Responsibilities:**
  - Coordinate insider threat investigations (access revocation, HR policy enforcement)
  - Manage employee communications during security events
  - Advise on disciplinary action following confirmed malicious insider activity
  - Ensure staff wellbeing support during extended incident response

### 4.6 MSXI Governance Liaison
- **Assigned To:** MSXI Data Governance Officer (DGO)
- **Authority:** Parent-company compliance reporting
- **Key Responsibilities:**
  - Report incident to MSXI corporate governance within defined SLA
  - Track TISAX / ISO 27001 compliance implications
  - Maintain cross-business-unit data lineage during incident (what data was affected, whose data)
  - Coordinate with MSXI Group CISO if P1 incident affects multiple business units

### 4.7 Cloud Infrastructure Lead
- **Assigned To:** Platform Engineer (Terraform / GCP)
- **Authority:** Infrastructure-level containment and recovery
- **Key Responsibilities:**
  - Execute Terraform-driven infrastructure changes (`smart-audit-engine-prd` Terraform state)
  - Isolate affected GCP resources via VPC firewall rules and Cloud Armor policy updates
  - Manage Cloud Storage bucket lockdown (`gs://appraiso-evidence-*`, `gs://appraiso-backups-*`)
  - Coordinate Cloud Run revision rollback or service suspension
  - Validate infrastructure state matches approved Terraform baseline post-recovery

### 4.8 Database Recovery Lead
- **Assigned To:** Database Administrator (DBA)
- **Authority:** Cloud SQL data integrity and recovery decisions
- **Key Responsibilities:**
  - Assess Cloud SQL MS SQL Server impact (data corruption, unauthorized access, exfiltration)
  - Initiate Point-In-Time Recovery (PITR) procedures if data integrity is compromised
  - Validate Cloud SQL audit logs for unauthorized query activity
  - Coordinate encrypted backup restoration from `gs://appraiso-sql-backups-prd`
  - Confirm data integrity post-recovery before returning system to production

---

## 5. Cross-Functional RACI Matrix Summary

| Activity | IC | Tech Lead | Comms Lead | Legal Lead | HR Lead | Gov. Liaison | Cloud Infra | DB Recovery |
|----------|----|-----------|-----------|-----------|---------|-----------|-----------|----|
| **Identify / Detect** | A | R | I | I | I | I | C | C |
| **Contain** | A | R | I | C | C | I | R | C |
| **Eradicate** | A | R | I | C | I | I | R | R |
| **Recover** | A | C | I | I | I | I | R | R |
| **Communicate (Internal)** | A | C | R | C | C | R | I | I |
| **Communicate (External)** | A | I | R | C | I | C | I | I |
| **Post-Incident Review** | A | R | C | C | C | R | C | C |

*R=Responsible, A=Accountable, C=Consulted, I=Informed*

---

## 6. Role Activation Triggers

| Trigger | Roles Activated |
|---------|----------------|
| Any P1/P2 alert or anomaly detected | IC, Technical Lead, Cloud Infra Lead |
| PII/data breach suspected | + Legal/Compliance Lead, MSXI Governance Liaison |
| External media inquiry | + Communications Lead |
| Employee suspected as threat actor | + HR Lead |
| MSXI parent-company notification required | + MSXI Governance Liaison |
| Cloud SQL data integrity compromise | + Database Recovery Lead |
| GCP project-level compromise | Full IR team activation |

---

## 7. Files in This Folder

| File | Purpose |
|------|---------|
| `START_HERE.md` | This guide — master reference |
| `APPRAISO_IR_ROLES_AND_RESPONSIBILITIES_POLICY.md` | Formal policy POL-SEC-CIS-17.5 |
| `ANNUAL_REVIEW_RECORD.md` | Annual sign-off record |
| `CIS_17_5_AUDITOR_EVIDENCE.csv` | Auditor evidence (8 PASS rows) |
| `CIS_17_5_IR_ROLES_AND_RACI_MATRIX.csv` | RACI data matrix |
| `generate_cis17_5_standalone_doc.py` | Python Word/HTML document generator |
| `scripts/verify_repo_ir_roles_baseline.ps1` | PowerShell offline audit script |

---

## 8. Auditor Verification Steps

1. **Confirm role assignments exist:** Check `CIS_17_5_IR_ROLES_AND_RACI_MATRIX.csv` — 8 roles must be populated with named titles
2. **Policy signed:** `APPRAISO_IR_ROLES_AND_RESPONSIBILITIES_POLICY.md` must have approval signatures
3. **RACI completeness:** Every column (Identify/Contain/Eradicate/Recover/Communicate) has at least one R (Responsible) entry
4. **Cross-functional coverage:** Legal, HR, Communications, and Governance roles must be included (not just IT)
5. **Training evidence:** Annual review record must document role-holder IR training completion
6. **Run audit script:** Execute `scripts/verify_repo_ir_roles_baseline.ps1` — all checks must PASS
7. **Annual review:** `ANNUAL_REVIEW_RECORD.md` must be signed by IC and dated within last 12 months

---

## 9. Related Controls

| Control | Relationship |
|---------|-------------|
| CIS 17.1 | IR Plan must reference these roles |
| CIS 17.3 | Incident response testing validates role-holder readiness |
| CIS 17.4 | IR team contacts maintained in communications plan |
| CIS 17.6 | Communication mechanisms for these role-holders |
| CIS 5.1 | IAM roles aligned to IR technical authority |

---

*Document Owner: Head of Cloud Security | Last Updated: 2026-11-18 | Next Review: November 2027*
