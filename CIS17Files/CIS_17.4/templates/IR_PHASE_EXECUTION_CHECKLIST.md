# Appraiso Incident Response Phase Execution Checklist
## Operational Reference: POL-SEC-CIS-17.4 | CIS Safeguard 17.4 (IG2)

> **Instructions for Responders:**  
> Use this checklist during an active security incident to ensure no containment, forensic preservation, or compliance reporting steps are missed. Check each item as completed and document timestamps in UTC.

---

## Incident Header
- **Incident ID:** `INC-2026-XXXX`
- **Declared Severity:** `[ ] Tier 1 (Critical)` / `[ ] Tier 2 (High)` / `[ ] Tier 3 (Medium)`
- **Assigned Incident Commander:** Head of Cloud Security
- **Assigned Lead Technical Responder:** Lead DevOps Engineer
- **Date & Time Declared (UTC):** `YYYY-MM-DD HH:MM UTC`

---

## Phase 2: Identification & Triage Checklist (< 15 Minutes)
- [ ] Incident alert/report intake acknowledged (<15 min SLA).
- [ ] Initial war room opened in Microsoft Teams (`#appraiso-cloud-incidents`).
- [ ] Verification complete: Ruled out false positive or benign deployment error.
- [ ] Severity tier assigned (Tier 1 Critical, Tier 2 High, Tier 3 Medium).
- [ ] In-scope assets identified (Cloud Run, Cloud SQL, GCS, WIF, Secret Manager, Qdrant).
- [ ] Initial broadcast sent to internal Technical Command team.

---

## Phase 3: Immediate Containment Checklist (< 1 Hour)
- [ ] **Forensic Preservation:** Audit log filters pinned; relevant Cloud Logging exports initiated before system state changes.
- [ ] **IAM / Key Containment (if applicable):**
  - [ ] Compromised service account disabled: `gcloud iam service-accounts disable <SA>`
  - [ ] Rogue IAM key deleted / revoked.
- [ ] **CI/CD / WIF Containment (if applicable):**
  - [ ] GitHub Actions WIF pool `appraiso-msxi-wif` provider temporarily suspended.
  - [ ] Malicious GitHub commit or workflow run terminated and branch protected.
- [ ] **Data Layer Containment (if applicable):**
  - [ ] Cloud SQL authorized networks restricted to Private Service Access VPC IP only.
  - [ ] Public bucket permissions revoked (`gcloud storage buckets remove-iam-policy-binding`).
- [ ] **Compute VM Containment (if applicable):**
  - [ ] Qdrant Vector DB disk snapshot captured for forensics.
  - [ ] Quarantine firewall tag applied to isolate VM from outbound internet.

---

## Phase 4: Eradication Checklist
- [ ] Root cause vector identified (leaked key, vulnerability, misconfiguration).
- [ ] All database, API, and vendor credentials rotated in Google Secret Manager.
- [ ] Rogue IAM users, permissions, or service accounts permanently removed.
- [ ] Verified clean container image digest deployed to Cloud Run via Terraform.
- [ ] System re-scanned with Google Security Command Center to confirm threat absence.

---

## Phase 5: Recovery & Pre-Cutover Checklist (Connecting to CIS 11)
- [ ] Cloud SQL Point-in-Time Recovery (PITR) executed to known-clean timestamp (if data corrupted).
- [ ] Database consistency check (`DBCC CHECKDB`) executed with 0 errors reported.
- [ ] GCS Soft-Deleted evidence objects restored via `gcloud storage restore`.
- [ ] Secret Manager updated with new database connection string.
- [ ] Synthetic smoke test appraisal transaction successfully executed.
- [ ] Production traffic re-enabled for dealerships.

---

## Phase 6: Compliance Escalation & Post-Mortem Checklist
- [ ] **Statutory Reporting Clock Evaluated:**
  - [ ] **CERT-In (<6h):** Required if cyber incident affected Indian cloud infrastructure or data.
  - [ ] **GDPR (<72h):** Required if EU dealership or user PII was exfiltrated.
  - [ ] **DPDP Act:** Evaluated with Legal Counsel.
  - [ ] **Cyber Insurance (<24h):** Claims carrier notified.
- [ ] All containment and recovery actions documented in incident timeline.
- [ ] Blameless Post-Incident Review (PIR) meeting scheduled within 15 business days.
- [ ] Remediation action items assigned in Jira to permanently update Terraform IaC.
