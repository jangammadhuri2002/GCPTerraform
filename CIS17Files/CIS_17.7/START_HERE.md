# CIS 17.7 — Conduct Routine Incident Response Exercises
## START HERE: Master Implementation & Auditor Guide
### Appraiso / MSX International · GCP Project: `newaiproject-510015`
**Effective Date:** November 18, 2026 | **Control Classification:** IG2  
**Policy Document:** `POL-SEC-CIS-17.7` | **Owner:** Head of Cloud Security

---

## 1. Control Summary

**CIS Control 17.7** requires that organizations conduct routine incident response (IR) exercises to validate, test, and improve their IR capabilities before a real incident occurs. Exercises surface gaps in playbooks, communication chains, tooling access, and team decision-making in a low-risk environment.

| Attribute | Value |
|-----------|-------|
| CIS Control | 17.7 — Conduct Routine Incident Response Exercises |
| Implementation Group | IG2 |
| Asset Type | Process |
| Security Function | Respond |
| Appraiso Policy | `POL-SEC-CIS-17.7` |
| Minimum Exercise Cadence | Annual tabletop (mandatory) + quarterly technical drills (recommended) |
| Responsible Team | Cloud Security & DevOps |

---

## 2. Why This Control Matters for Appraiso

Appraiso processes **vehicle appraisal PII**, dealer pricing data, and ML-model outputs on behalf of MSXI automotive clients. A single uncontrolled security incident — credential compromise in the CI/CD pipeline, data destruction in Cloud SQL, or Firebase Auth token abuse — could affect dealer operations across multiple MSXI regions.

Routine exercises ensure:
- **Playbooks are tested**: The IR runbooks in `CIS_17.4/` are operationally validated, not just theoretically sound.
- **Team muscle memory**: DevOps and security personnel know exactly which GCP console screens, `gcloud` commands, and escalation paths to use under pressure.
- **Gaps surface early**: Missing access, broken alert pipelines, or unclear ownership is discovered in exercises — not during production incidents.
- **Regulatory readiness**: MSXI's data governance requirements and contractual SLAs to automotive OEM clients demand demonstrable IR competency.

---

## 3. Appraiso Exercise Programme Structure

### 3.1 Exercise Calendar

| Cadence | Exercise Type | Minimum Requirement |
|---------|--------------|---------------------|
| Annual (Q4) | Full Cross-Functional Tabletop Simulation | ✅ **Mandatory** |
| Quarterly | Technical Drill (GCP-specific, targeted) | ✅ **Strongly Recommended** |
| Ad-hoc | Red Team / Purple Team Engagement | Optional (IG3+ maturity) |
| Post-major-incident | Post-Incident Tabletop Replay | Triggered by Tier 1 incidents |

The annual tabletop is typically scheduled in Q4 to align with MSXI's annual security review cycle. The inaugural exercise **EX-2026-01** was completed on **November 18, 2026**.

### 3.2 Exercise Types

#### Tabletop Simulation (Cross-Functional)
A facilitated, discussion-based exercise where participants talk through their responses to a realistic attack or failure scenario. No live GCP resources are affected.

- **Format**: 2–4 hour facilitated session, conference room or video call
- **Participants**: Full IR team roster (see §5)
- **Outputs**: Exercise After-Action Report, gap list, updated playbooks
- **Tools**: This folder's templates — `IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md` and `IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md`

#### Technical Drill (GCP-Specific)
Hands-on validation of a specific technical response procedure using non-production GCP environments (`smart-audit-engine-npd` or `smart-audit-engine-qa`).

- **Format**: 1–3 hour hands-on session in NPD/QA environment
- **Participants**: DevOps Lead, Cloud Security, optionally Cloud SQL DBA
- **Outputs**: Drill log, CLI command verification, Cloud SQL restore test results
- **Example drills**: PITR restore, Cloud Run service rollback, WIF token revocation, Secret Manager rotation

#### Red Team / Purple Team Engagement
An adversarial simulation using internal or external security testers to attack Appraiso's GCP infrastructure and test detection/response capabilities.

- **Format**: Planned engagement (days to weeks)
- **Participants**: Security team + Red Team (internal/vendor)
- **Outputs**: Red Team Report, purple-team findings, detection gap analysis
- **Cadence**: Optional at IG2; planned for Cycle 2 (2027) maturity uplift

---

## 4. Exercise Scenarios

Appraiso exercises are built around realistic threat scenarios specific to the platform's GCP architecture and data sensitivity.

### Scenario 1: GCP Credential Compromise & WIF Token Exfiltration
**Threat**: A GitHub Actions workflow secret is exposed (e.g., via a public fork or OIDC misconfiguration), granting an attacker short-lived GCP credentials via the `appraiso-msxi-wif` Workload Identity Federation pool.

**What is tested**:
- Detection of anomalous GCP API calls (Audit Log review in Cloud Logging)
- Revocation of the WIF token / disabling the OIDC pool provider
- Identification and rotation of any downstream secrets in Secret Manager
- Communication to MSXI Governance Liaison per RACI in `CIS_17.4/`

**GCP Assets Involved**: WIF pool `appraiso-msxi-wif`, IAM service accounts, Cloud Audit Logs, Secret Manager

---

### Scenario 2: Cloud SQL Ransomware / Data Corruption
**Threat**: An authorized internal user or compromised service account executes malicious SQL DDL commands that truncate or corrupt the production `appraiso-mssql-prod` Cloud SQL instance's vehicle appraisal database.

**What is tested**:
- Discovery timeline: how quickly is the corruption detected?
- PITR (Point-in-Time Recovery) invocation for Cloud SQL
- Communication to affected MSXI clients / dealer portals
- Evidence preservation (Audit Logs, Cloud SQL logs)
- Decision-making on RTO vs. data loss tolerance

**GCP Assets Involved**: Cloud SQL MS SQL Server (`appraiso-mssql-prod`), automated backups, Cloud Storage backup bucket

---

### Scenario 3: Firebase Authentication Abuse
**Threat**: An attacker harvests Firebase Auth tokens from a compromised dealer endpoint and uses them to impersonate dealer users, accessing vehicle PII and pricing data via the `appraiso-backend-api` Cloud Run service.

**What is tested**:
- Anomaly detection: impossible travel, bulk record access patterns
- Firebase Auth user revocation procedures
- Cloud Run service: log-based alerting on anomalous request patterns
- PII breach notification obligations (MSXI DPO, potentially OEM clients)

**GCP Assets Involved**: Firebase Auth, Cloud Run (`appraiso-backend-api`), Cloud Logging, Cloud Armor

---

### Scenario 4: Qdrant Vector DB VM Compromise
**Threat**: The GCE VM hosting the Qdrant vector database (`qdrant-vm` in `newaiproject-510015`) is compromised via an exposed API port, allowing an attacker to query or exfiltrate ML embeddings and vehicle data vectors.

**What is tested**:
- Network isolation: firewall rule lockdown of Qdrant port
- VM snapshot for forensic preservation
- Assessment of data exfiltration scope (which embeddings were accessible?)
- Vertex AI pipeline impact assessment (is the AI model re-training pipeline affected?)

**GCP Assets Involved**: GCE VM (Qdrant), VPC firewall rules, Cloud Storage (ML evidence bucket), Vertex AI pipelines

---

### Scenario 5: Supply Chain / Third-Party Dependency Compromise (Tabletop)
**Threat**: A popular Python or Node.js package used by `appraiso-backend-api` is found to contain malicious code that exfiltrates environment variables (including Secret Manager-bound secrets) to an external attacker.

**What is tested**:
- Discovery: Dependabot / Artifact Registry scanning alert handling
- Cloud Run service revision rollback procedure
- Secret Manager secret rotation: Mailgun API keys, Cloud SQL passwords, Vertex AI credentials
- GitHub Actions workflow lockdown (dependency pinning enforcement)

**GCP Assets Involved**: Cloud Run, Artifact Registry, Secret Manager, GitHub Actions OIDC

---

## 5. Exercise Participants & Roles

| Role | Individual / Team | Responsibilities During Exercise |
|------|------------------|----------------------------------|
| **Exercise Facilitator / IR Commander** | Head of Cloud Security | Facilitates scenario, enforces inject timeline, captures decisions |
| **Technical Lead** | Lead DevOps Engineer | Demonstrates or describes technical response actions |
| **GCP Infrastructure** | DevOps Team | Executes GCP-specific response steps (IAM, Cloud Run, Cloud SQL) |
| **Data & Governance** | MSXI Data Governance Officer | Advises on PII obligations, breach notification, client impact |
| **Executive Observer** | MSXI Executive Sponsor | Optional; provides authority for escalation decisions |
| **Scribe / Documenter** | Rotating team member | Captures all decisions, timelines, and gaps during exercise |

---

## 6. Exercise Planning Process

### Pre-Exercise (T-30 days)
1. Select scenario from §4 or define a new scenario based on threat intelligence
2. Complete `templates/IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md` and distribute to participants
3. Review the relevant IR playbook(s) from `CIS_17.4/`
4. For technical drills: pre-configure NPD/QA environment and test tooling access
5. Send calendar invites; confirm all required participants are available

### During Exercise
1. Facilitator reads Scenario Brief
2. Inject timeline proceeds (timed events, one at a time)
3. Participants discuss/demonstrate response at each inject
4. Scribe logs all decisions, timelines discussed, and gaps noticed
5. Debrief: open discussion of what worked and what didn't

### Post-Exercise (T+5 business days)
1. Facilitator completes `templates/IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md`
2. After-Action Report shared with all participants for review
3. Gaps and follow-up actions logged in `CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv`
4. Playbook updates assigned from gap list (tracked in GitHub issues)
5. After-Action Report archived in this folder: `CIS_17.7/after_action_reports/`

---

## 7. Evidence & Audit Artefacts

| Artefact | Location | Purpose |
|----------|----------|---------|
| Exercise schedule & log | `CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv` | Master record of all exercises planned/completed |
| Auditor evidence | `CIS_17_7_AUDITOR_EVIDENCE.csv` | CIS compliance evidence for auditors |
| Exercise plan templates | `templates/IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md` | Pre-exercise planning document |
| After-action report template | `templates/IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md` | Post-exercise structured report |
| Annual review | `ANNUAL_REVIEW_RECORD.md` | Programme annual sign-off |
| Word/HTML report | Generated by `generate_cis17_7_standalone_doc.py` | Formal compliance report for MSXI governance |

---

## 8. Auditor Checklist

Auditors verifying CIS 17.7 compliance for Appraiso should validate:

- [ ] **Policy exists and is current**: `APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md` dated within 12 months
- [ ] **Minimum annual tabletop conducted**: `CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv` shows at least one COMPLETED tabletop in the last 12 months
- [ ] **Exercise covers GCP-specific scenarios**: Scenarios reference actual Appraiso GCP assets (WIF, Cloud SQL, Firebase, Cloud Run)
- [ ] **Required participants attended**: Exercise log includes IR Commander, Technical Lead, and DevOps team
- [ ] **After-Action Report exists**: Filed AAR for each completed exercise
- [ ] **Follow-up actions tracked**: Gaps from exercises are logged with owners and due dates
- [ ] **Annual programme review completed**: `ANNUAL_REVIEW_RECORD.md` signed within 12 months
- [ ] **Script passes offline audit**: `scripts/verify_repo_ir_exercises_baseline.ps1` returns all PASS

---

## 9. Quick-Start: Running the Audit Script

```powershell
# From the CIS_17.7 directory:
cd d:\appraiso-demo\CIS17Files\CIS_17.7
.\scripts\verify_repo_ir_exercises_baseline.ps1

# Output: CIS_17_7_AUDITOR_EVIDENCE.csv in current directory
# Review summary table printed to console
```

---

## 10. Generating the Compliance Report

```bash
# From the CIS_17.7 directory (requires python-docx):
pip install python-docx
python generate_cis17_7_standalone_doc.py

# Outputs:
#   Appraiso_CIS_17.7_IR_Exercises_Program.docx
#   Appraiso_CIS_17.7_IR_Exercises_Program.html
```

---

*Document Owner: Head of Cloud Security — Appraiso / MSX International*  
*Next Review Due: November 2027 | Repository: `SnehaMadhuriJangam/appraisoterraform`*
