# Annual Review Record – CIS 17.9: Incident Threshold Classification
## Policy: POL-SEC-CIS-17.9 | Appraiso Platform

---

## Review Cycle 1 – Initial Baseline

| Field | Value |
|-------|-------|
| **Review Date** | 2026-11-18 |
| **Review Type** | Initial Baseline (Cycle 1) |
| **Policy Version Reviewed** | 1.0 |
| **CIS Control** | CIS Controls v8 – Safeguard 17.9 (IG3) |
| **GCP Project Scope** | `newaiproject-510015` (NPD/QA/PROD) |
| **Next Review Due** | 2027-11-18 |

---

## Review Findings

| Finding # | Finding Type | Description | Resolution |
|-----------|-------------|-------------|-----------|
| F-001 | Initial Baseline | Four-tier severity classification (Tier 0–3) established with Appraiso-specific examples. | Accepted as baseline. |
| F-002 | Initial Baseline | Mandatory notification matrix defined for MSXI Governance (Tier 2+), Legal/Compliance (Tier 2+ with PII / Tier 3), GDPR-adjacent regulatory (72-hr Tier 3), TISAX (Tier 3), and GCP Security Team (Tier 2+). | Accepted as baseline. |
| F-003 | Initial Baseline | Classification decision authority matrix established mapping tier escalation to named roles (IR Team Lead, IR Commander, MSXI Governance). | Accepted as baseline. |
| F-004 | Initial Baseline | Threshold matrix CSV (`CIS_17_9_INCIDENT_THRESHOLD_AND_CLASSIFICATION_MATRIX.csv`) created with 16 rows covering all four tiers. | Accepted as baseline. |
| F-005 | Initial Baseline | Specific Appraiso assets mapped to each tier: Firebase Auth, `appraiso-backend-api`, `appraiso-mssql-prod`, `qdrant-vm-prod`, `appraiso-msxi-wif` WIF pool, Vertex AI, Terraform state bucket. | Accepted as baseline. |
| F-006 | Initial Baseline | Response SLAs defined per tier: Tier 0 (24-hr auto), Tier 1 (4-hr IR response), Tier 2 (2-hr IR Commander + 8-hr containment), Tier 3 (1-hr notification + 72-hr regulatory). | Accepted as baseline. |
| F-007 | Recommendation | Tabletop exercise for Tier 3 (PII exfiltration scenario using `appraiso-mssql-prod`) scheduled for Q1 2027. | Scheduled — to be completed by 2027-03-31. |
| F-008 | Recommendation | Integrate threshold tier classification into PagerDuty alert routing rules. | To be completed by 2027-01-31. |

---

## Threshold Verification Summary

| Tier | Coverage | Asset Examples Defined | Notification Chain Defined | SLA Defined |
|------|----------|----------------------|--------------------------|------------|
| Tier 0 (Event) | ✅ Complete | 5 examples | Automated only | 24-hr auto-resolve |
| Tier 1 (Incident) | ✅ Complete | 6 examples | IR Team Lead | 4-hr initial / 24-hr containment |
| Tier 2 (Significant) | ✅ Complete | 7 examples | IR Commander + MSXI + GCP | 2-hr initial / 8-hr containment |
| Tier 3 (Critical) | ✅ Complete | 5 examples | Executive + Legal + Regulatory | 1-hr notify / 72-hr regulatory |

---

## Regulatory Coverage Verification

| Regulation / Framework | Coverage Status | Notes |
|-----------------------|----------------|-------|
| GDPR-adjacent (EU dealer/user PII) | ✅ Covered | Tier 3 trigger; 72-hr notification SLA |
| TISAX (automotive data) | ✅ Covered | Tier 3 trigger; per assessor contractual SLA |
| CCPA (California users) | ✅ Covered | Tier 3 trigger; default 72-hr assumed |
| GCP Shared Responsibility | ✅ Covered | Tier 2+ GCP Security Team contact |
| MSXI Corporate Policy | ✅ Covered | Tier 2+ MSXI Governance notification |

---

## Sign-Off

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Head of Cloud Security | [Head of Cloud Security] | _________________________ | 2026-11-18 |
| MSXI Data Governance Officer | [MSXI DGO] | _________________________ | 2026-11-18 |
| Lead DevOps Engineer | [Lead DevOps Engineer] | _________________________ | 2026-11-18 |

---

## Schedule of Future Reviews

| Cycle | Review Date | Trigger Type |
|-------|------------|-------------|
| Cycle 1 | 2026-11-18 | ✅ Initial Baseline (complete) |
| Cycle 2 | 2027-11-18 | Annual scheduled review |
| Cycle 3 | 2028-11-18 | Annual scheduled review |
| Ad-hoc | As needed | Post-incident, regulatory change, new service |

---

*Policy: POL-SEC-CIS-17.9 | Appraiso Platform | GCP Project: `newaiproject-510015`*  
*CIS Controls v8 – Safeguard 17.9 (IG3) | Document maintained by Head of Cloud Security*
