# Appraiso Incident Response Exercises Programme Policy
## Document ID: `POL-SEC-CIS-17.7`
**Classification:** Internal — Security Policy  
**Owner:** Head of Cloud Security  
**Company:** Appraiso / MSX International (MSXI)  
**GCP Project Scope:** `newaiproject-510015` (NPD: `smart-audit-engine-npd`, QA: `smart-audit-engine-qa`, PROD: `smart-audit-engine-prd`)  
**Effective Date:** November 18, 2026  
**Review Cycle:** Annual — Next Review Due: November 2027  
**CIS Control:** 17.7 — Conduct Routine Incident Response Exercises (IG2)

---

## 1. Purpose

This policy establishes Appraiso's requirements for conducting routine Incident Response (IR) exercises to validate the effectiveness of IR plans, playbooks, communication chains, and team capabilities before a real security incident occurs.

Routine exercises are required to ensure that all personnel with IR roles can execute their responsibilities effectively, that tooling and access are confirmed to work, and that gaps are identified and remediated proactively.

---

## 2. Scope

This policy applies to:
- All GCP infrastructure operated by Appraiso in projects `newaiproject-510015`, `smart-audit-engine-npd`, `smart-audit-engine-qa`, and `smart-audit-engine-prd`
- All Appraiso services: Cloud Run (`appraiso-backend-api`), Cloud SQL (`appraiso-mssql-prod`), Cloud Storage (evidence/data buckets), Firebase Authentication, Qdrant Vector DB (GCE VM), Vertex AI, Document AI, Mailgun integration
- Workload Identity Federation pool `appraiso-msxi-wif` (GitHub OIDC → GCP)
- All personnel with designated IR roles as defined in `CIS_17.1/APPRAISO_IR_ROLES_RACI_POLICY.md`
- Third-party responders and MSXI governance stakeholders

---

## 3. Policy Statements

### 3.1 Minimum Exercise Frequency

| Exercise Type | Minimum Frequency | Status |
|--------------|------------------|--------|
| Full Cross-Functional Tabletop Simulation | **Annual (mandatory)** | ✅ Required |
| Technical Drill (GCP-specific, targeted) | Quarterly (recommended) | 🔵 Strongly Recommended |
| Red Team / Purple Team Engagement | As scope allows | Optional |
| Post-incident tabletop replay | After every Tier 1 incident | Triggered |

Failure to conduct the annual mandatory tabletop shall constitute a policy non-compliance finding, reportable to the MSXI Data Governance Officer.

### 3.2 Exercise Types and Formats

#### 3.2.1 Tabletop Simulation
A facilitated, discussion-based exercise in which participants verbally walk through their response to a scripted scenario. No production systems are affected.

Requirements:
- Minimum duration: **2 hours**
- Facilitator: IR Commander (Head of Cloud Security) or designated deputy
- Written exercise plan distributed ≥ 7 calendar days before the exercise
- After-Action Report completed within 5 business days of the exercise

#### 3.2.2 Technical Drill
A hands-on exercise validating a specific technical IR capability (e.g., Cloud SQL PITR restore, Cloud Run service rollback, WIF token revocation) using the NPD or QA GCP environment.

Requirements:
- Minimum duration: **1 hour**
- Must use `smart-audit-engine-npd` or `smart-audit-engine-qa` — never production `smart-audit-engine-prd`
- Results (commands run, timings, success/failure) must be documented
- After-Action summary completed within 3 business days

#### 3.2.3 Red Team / Purple Team Engagement
An adversarial simulation in which a designated red team (internal or external) attempts to attack Appraiso's GCP environment, while the blue team defends and detects.

Requirements:
- Written Rules of Engagement (RoE) signed before the engagement begins
- Production environment impact must be pre-approved by the MSXI Governance Liaison
- Full engagement report required

---

## 4. Required Exercise Scenarios

Each annual tabletop exercise must include at least one scenario from each of the following mandatory categories. Technical drills must cover at least one scenario annually:

### 4.1 Mandatory Scenario Categories

#### Category A: GCP Infrastructure Compromise
At minimum, one scenario must test response to a GCP credential or identity compromise. Specific Appraiso scenarios include:

- **WIF Token Exfiltration**: The `appraiso-msxi-wif` Workload Identity Federation OIDC pool is abused; a GitHub Actions workflow leaks short-lived GCP credentials. Tests: anomaly detection in Cloud Audit Logs, IAM account suspension, WIF provider disablement, Secret Manager rotation.
- **Service Account Key Compromise**: A long-lived service account key is discovered in a public GitHub repository. Tests: IAM key revocation, audit log review for key usage, downstream secret rotation.

#### Category B: PII Data Breach
At least one scenario annually must simulate unauthorized access to or exfiltration of Appraiso-held PII (vehicle owner data, dealer contact information).

- **Firebase Auth Abuse**: Stolen Firebase Auth tokens used to impersonate dealer users on `appraiso-backend-api`. Tests: Firebase Auth user revocation, Cloud Run traffic analysis, PII breach notification obligations.
- **Cloud Storage Data Exfiltration**: Misconfigured Cloud Storage bucket ACL exposes vehicle PII. Tests: Bucket ACL lockdown, Cloud Audit Log review, data subject notification.

#### Category C: Ransomware / Data Destruction
At least one scenario annually must simulate malicious destruction or encryption of Appraiso data.

- **Cloud SQL Data Corruption**: Malicious DDL wipes the production `appraiso-mssql-prod` database. Tests: PITR invocation, backup restore validation, RTO/RPO decision-making, client notification.
- **Cloud Storage Object Deletion**: Versioned objects in evidence/data buckets are bulk-deleted. Tests: Soft-delete / versioning recovery, Cloud Audit Log forensics.

#### Category D: AI/ML Pipeline Interference (Recommended)
- **Qdrant VM Compromise**: GCE VM hosting Qdrant vector DB is compromised. Tests: VM isolation via firewall rules, snapshot capture, Vertex AI pipeline impact assessment.

---

## 5. Required Participants

All exercises must include representation from the following roles:

| Role | Required For | Minimum Participation |
|------|-------------|----------------------|
| IR Commander (Head of Cloud Security) | All exercise types | Mandatory |
| Technical Lead (Lead DevOps Engineer) | All exercise types | Mandatory |
| DevOps Team members | All exercise types | At least 2 engineers |
| MSXI Data Governance Officer | Annual tabletop | Mandatory |
| MSXI Executive Sponsor | Annual tabletop | Strongly Recommended |
| Affected Service Owners | Scenario-specific | As required by scenario |
| Scribe / Documenter | All exercise types | Mandatory (rotating) |

Exercises where mandatory participants are absent without documented prior approval may need to be rescheduled. Absence must be noted in the After-Action Report.

---

## 6. Exercise Documentation Requirements

### 6.1 Pre-Exercise Plan
Every exercise must have a written exercise plan prepared before the exercise begins. The plan must use or be consistent with `templates/IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md` and include:

- Exercise ID, type, date, and location/format
- Scenario Brief (threat narrative, assumed pre-conditions)
- Inject Timeline (timed events injected during the exercise)
- Discussion Questions (for tabletops)
- Evaluation Criteria (what does a good response look like?)
- Participant list and roles

### 6.2 After-Action Report (AAR)
An After-Action Report must be completed for every exercise using `templates/IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md`. The AAR must include:

- Exercise summary (type, date, participants, scenario)
- What went well
- Gaps and deficiencies identified
- Follow-up action items (with owner, due date, priority)
- Recommendation for playbook updates

**AAR Deadline**: 5 business days after tabletop; 3 business days after technical drill.

### 6.3 Exercise Log
All exercises (planned and completed) must be recorded in `CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv` with status (SCHEDULED / IN-PROGRESS / COMPLETED / CANCELLED).

---

## 7. Gap Remediation

Gaps and action items identified during exercises must be:
1. Logged in the After-Action Report with an assigned owner and due date
2. Tracked in the Appraiso GitHub repository (`SnehaMadhuriJangam/appraisoterraform`) as labelled issues (`ir-exercise-gap`)
3. Reviewed at the next exercise planning session for closure

Critical gaps (those affecting ability to contain a Tier 1 incident) must be remediated within **30 calendar days**.

---

## 8. Integration with IR Programme

This policy operates within the broader Appraiso IR programme:

| CIS Control | Integration Point |
|-------------|------------------|
| CIS 17.1 | IR roles exercised must match the RACI defined in `POL-SEC-CIS-17.1` |
| CIS 17.3 | Playbooks tested in exercises are maintained under `POL-SEC-CIS-17.3` |
| CIS 17.4 | Communication procedures exercised must match `POL-SEC-CIS-17.4` |
| CIS 17.8 | Post-exercise Post-Incident Reviews follow `POL-SEC-CIS-17.8` |
| CIS 17.9 | Escalation thresholds referenced in exercise scenarios from `POL-SEC-CIS-17.9` |

---

## 9. Compliance & Enforcement

Non-compliance with this policy may result in:
- Escalation to the MSXI Chief Information Security Officer
- Notation in MSXI's annual security compliance report to automotive OEM clients
- Mandatory remediation plan with executive sponsorship

The Head of Cloud Security is responsible for tracking compliance and reporting status quarterly to the MSXI Data Governance Officer.

---

## 10. Annual Review

This policy must be formally reviewed annually. Review activities include:
- Validating that scenarios remain relevant to the current GCP architecture
- Confirming participant roles and contact details are current
- Incorporating lessons learned from completed exercises
- Updating exercise schedule for the coming year

**Current Review Cycle:** Cycle 1 — Initial Baseline (November 18, 2026)  
**Next Review Due:** November 2027

---

## 11. Document Control

| Version | Date | Author | Change Summary |
|---------|------|--------|----------------|
| 1.0 | 2026-11-18 | Head of Cloud Security | Initial baseline — CIS 17.7 IG2 compliance |

---

*Policy ID: POL-SEC-CIS-17.7 | Classification: Internal Security Policy*  
*Appraiso / MSX International | GCP: `newaiproject-510015`*
