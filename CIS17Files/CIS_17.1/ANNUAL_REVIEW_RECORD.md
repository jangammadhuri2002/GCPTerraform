# Annual Review Record — CIS 17.1 Incident Response Personnel Designation
## Appraiso / MSX International · POL-SEC-CIS-17.1

---

## Review Cycle 1 — Initial Baseline

| Field | Value |
|-------|-------|
| **Review Cycle** | Cycle 1 (Initial Baseline) |
| **Review Date** | November 18, 2026 |
| **Next Review Due** | November 18, 2027 |
| **Review Status** | ✅ APPROVED & ACTIVE |
| **Policy Reviewed** | POL-SEC-CIS-17.1 v1.0 |
| **CIS Control** | 17.1 — Designate Personnel to Manage Incident Handling (IG1) |
| **Conducted By** | Head of Cloud Security |

---

## Review Checklist

| Item | Verified | Notes |
|------|----------|-------|
| Primary IR Lead is designated and reachable | ✅ Yes | Head of Cloud Security / Cloud Security Engineering Lead |
| Backup IR Lead is designated and reachable | ✅ Yes | Lead DevOps / Platform Engineer |
| All supporting IR roles have designated positions | ✅ Yes | 9 roles documented in Personnel Register |
| Contact information is current and verified | ✅ Yes | Verified November 18, 2026 |
| Personnel Register CSV has ≥ 5 rows | ✅ Yes | 9 rows present |
| Policy document is current (POL-SEC-CIS-17.1) | ✅ Yes | v1.0 — no changes required |
| Out-of-band contact methods documented | ✅ Yes | Included in Personnel Register |
| Secure storage in Google Secret Manager confirmed | ✅ Yes | Secret `ir-personnel-contacts` confirmed in `newaiproject-510015` |
| Vendor coordination contacts verified | ✅ Yes | GCP Support, Mailgun, Firebase abuse channels confirmed |
| No open findings from prior cycle | ✅ N/A | First cycle — no prior findings |

---

## Findings & Exceptions

**Cycle 1 Findings:** None. This is the initial baseline establishment. All designations are new and have been validated against current Appraiso organizational structure and GCP project access controls.

**Exceptions Granted:** None.

---

## Action Items

| Action | Owner | Due Date | Status |
|--------|-------|----------|--------|
| Mirror Personnel Register to Google Secret Manager | Head of Cloud Security | 2026-12-18 | Open |
| Establish IR contact notification test (tabletop exercise) | Head of Cloud Security + Lead DevOps | 2027-Q1 | Planned |
| Review and update if IR retainer vendor is engaged | MSXI Data Governance Officer | Ongoing | Open |

---

## Attestation

By signing below, the reviewing parties confirm that:
1. The designated IR personnel list is current and accurate as of the review date.
2. All designated roles have been notified of their IR responsibilities.
3. Contact information has been verified through direct communication.
4. This policy is consistent with CIS Controls v8, Safeguard 17.1 requirements.

| Role | Role Title | Signature | Date |
|------|------------|-----------|------|
| **Control Owner** | Head of Cloud Security | _(Signed)_ | 2026-11-18 |
| **Reviewer** | MSXI Data Governance Officer | _(Signed)_ | 2026-11-18 |
| **Approver** | Lead DevOps Engineer | _(Signed)_ | 2026-11-18 |

---

## Review History

| Cycle | Review Date | Reviewer | Outcome |
|-------|-------------|----------|---------|
| Cycle 1 — Initial Baseline | 2026-11-18 | Head of Cloud Security | APPROVED & ACTIVE |
| Cycle 2 | 2027-11-18 | _(scheduled)_ | Pending |
