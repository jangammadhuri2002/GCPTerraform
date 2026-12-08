# Appraiso Data Recovery Execution & Verification Template
## Copy this template per recovery event or quarterly restore drill (POL-SEC-CIS-11.1)

| Field | Value |
| :--- | :--- |
| **Event / Drill ID** | `REC-YYYY-MM-DD-001` |
| **Type** | `[ ] Production Incident` / `[ ] Scheduled Restore Drill` |
| **Target Environment** | `DEV` / `NPD` / `QA` / `PROD` (`<PROJECT_ID>`) |
| **Recovery Lead** | `<Name / Role>` |
| **Clean Restore Point Timestamp (UTC)** | `YYYY-MM-DDTHH:MM:SSZ` |

---

## Pre-Restore Security Check
- [ ] Confirmed restore point predates incident/corruption timestamp.
- [ ] Confirmed target restore destination is isolated (clone / staging target) before production cutover.
- [ ] Confirmed least-privilege IAM on restore target (`public_access_prevention = "enforced"`, private VPC IP).

## Tier Execution Checklist (Strict Restore Order)
1. **Tier 0 (`<= 1h` RTO):** Secret Manager (`DC-08`), TF State (`DC-11`), GitHub IaC (`IAC-01`) — Status: `[ ]` | Actual Time: `___`
2. **Tier 1 (`<= 4h` RTO):** Cloud SQL PITR / Backup Restore (`DC-02,03,04,06,07,18,22`) — Status: `[ ]` | Actual Time: `___`
3. **Tier 1 (`<= 2h` post-DB):** Cloud Run Backend API (`APP-01`) — Status: `[ ]` | Actual Time: `___`
4. **Tier 2 (`<= 8h` RTO):** GCS Evidence & Signed Audit Reports (`DC-01`, `DC-09`) — Status: `[ ]` | Actual Time: `___`
5. **Tier 2 (`<= 8h` RTO):** Qdrant Vector DB (`DC-05`) — Status: `[ ]` | Actual Time: `___`
6. **Tier 3 (`<= 24h` RTO):** OEM Reference Docs & Static Assets (`DC-21`) — Status: `[ ]` | Actual Time: `___`

## Post-Restore Integrity Validation
- [ ] Cloud SQL `DBCC CHECKDB` passed with zero corruption errors.
- [ ] Sample AppraisalJobs / DealerUsers / AIAnalysisDetails row counts verified.
- [ ] Sample GCS evidence objects & signed PDF reports checksum/read verified.
- [ ] Qdrant vector search endpoint health & collection count verified.

## Sign-Off
- **Executed By:** `_________________`  **Date:** `__________`
- **Verified By (Cloud Security / DBA):** `_________________`  **Date:** `__________`
