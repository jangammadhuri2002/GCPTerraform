# Annual Review Record — CIS 17.7: Conduct Routine Incident Response Exercises
**Document ID:** `POL-SEC-CIS-17.7` | **Review Type:** Annual Policy & Programme Review  
**Organization:** Appraiso / MSX International  
**GCP Project:** `newaiproject-510015`

---

## Review Cycle 1 — Initial Baseline

| Field | Value |
|-------|-------|
| **Review Cycle** | Cycle 1 — Initial Baseline |
| **Review Date** | November 18, 2026 |
| **Review Conducted By** | Head of Cloud Security |
| **Policy Version Reviewed** | v1.0 |
| **Next Review Due** | November 2027 |
| **Review Outcome** | ✅ APPROVED — Baseline Established |

---

### Baseline Establishment Summary

This Cycle 1 review establishes the initial baseline for Appraiso's Incident Response Exercises Programme under CIS Control 17.7. As this is the programme's inaugural cycle, there are no prior exercises to review; the baseline documents:

1. **Programme structure established**: Exercise types (tabletop, technical drill, red team), cadence (annual tabletop mandatory, quarterly technical drills recommended), and templates are defined and available.

2. **Initial exercise completed**: Exercise `EX-2026-01` — Annual Tabletop on GCP Credential Compromise & WIF Token Abuse — was completed on November 18, 2026, satisfying the mandatory annual tabletop requirement for Cycle 1.

3. **Exercise schedule published**: `CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv` contains the full exercise schedule through Q2 2027, including two scheduled technical drills and the Q1 2027 annual tabletop.

4. **Templates available**: `IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md` and `IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md` are available in the `templates/` directory.

5. **Scenarios validated**: Five Appraiso-specific exercise scenarios have been defined, covering all mandatory categories (GCP infrastructure compromise, PII breach, ransomware/data destruction).

6. **Integration confirmed**: Exercise programme is integrated with CIS 17.1 (roles), 17.3 (playbooks), 17.4 (communication), 17.8 (post-incident reviews), and 17.9 (escalation thresholds).

---

### Findings & Gaps — Cycle 1

| Finding ID | Description | Severity | Owner | Resolution Due |
|------------|-------------|----------|-------|---------------|
| F-17.7-001 | No prior exercise history (inaugural programme) — no gaps from previous exercises to remediate | Informational | Head of Cloud Security | N/A |
| F-17.7-002 | Red Team / Purple Team engagement not yet scheduled — planned for 2027 maturity uplift (IG3) | Low | Head of Cloud Security | November 2027 |
| F-17.7-003 | Technical drill for Cloud SQL PITR (EX-2026-02) scheduled December 2026 — not yet completed at baseline | Low | Lead DevOps Engineer | December 31, 2026 |

---

### Scenario Coverage Assessment — Cycle 1

| Mandatory Category | Scenario Defined | Exercise Planned | Exercise Completed |
|-------------------|-----------------|-----------------|-------------------|
| GCP Infrastructure Compromise | ✅ WIF Token Exfiltration | ✅ EX-2026-01 | ✅ Nov 18, 2026 |
| PII Data Breach | ✅ Firebase Auth Abuse | ✅ EX-2027-02 | ⏳ Q2 2027 |
| Ransomware / Data Destruction | ✅ Cloud SQL Corruption | ✅ EX-2026-01 (partial) | ✅ Nov 18, 2026 |
| AI/ML Pipeline Interference | ✅ Qdrant VM Compromise | ✅ EX-2027-01 | ⏳ Q1 2027 |

---

### Policy Currency Check

| Section | Current? | Notes |
|---------|---------|-------|
| GCP asset references | ✅ Yes | All assets verified in `newaiproject-510015` |
| Participant roles and contacts | ✅ Yes | Aligned with `CIS_17.1/` RACI matrix |
| Scenario relevance | ✅ Yes | Scenarios match current threat landscape for automotive SaaS on GCP |
| Template availability | ✅ Yes | Both templates present in `templates/` directory |
| Integration with other CIS 17.x controls | ✅ Yes | Cross-references verified |

---

### Sign-Off

| Role | Name / Title | Signature (Electronic) | Date |
|------|-------------|----------------------|------|
| **Policy Owner** | Head of Cloud Security, Appraiso / MSXI | _[Signed electronically — record on file]_ | 2026-11-18 |
| **Data Governance** | MSXI Data Governance Officer | _[Signed electronically — record on file]_ | 2026-11-18 |
| **Technical Reviewer** | Lead DevOps Engineer | _[Signed electronically — record on file]_ | 2026-11-18 |

---

### Next Annual Review Checklist (November 2027)

- [ ] Confirm all scheduled exercises (EX-2026-02, EX-2027-01, EX-2027-02) were completed and have AARs
- [ ] Review all gaps identified in exercise AARs — verify remediation
- [ ] Update exercise schedule for Cycle 2 (2027–2028)
- [ ] Assess whether Red Team engagement should be scheduled for Cycle 2
- [ ] Validate that scenarios remain relevant to Appraiso's current GCP architecture
- [ ] Confirm participant roster is current
- [ ] Update policy version to v2.0 if material changes required

---

*Annual Review Record — Appraiso CIS 17.7 | Cycle 1 Initial Baseline | 2026-11-18*
