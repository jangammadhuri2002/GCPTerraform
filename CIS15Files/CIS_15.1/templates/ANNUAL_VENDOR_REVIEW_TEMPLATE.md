# Appraiso Annual Service Provider Recertification & Review Template
**Template Identifier:** `TMP-SEC-CIS-15.1-ANNUAL-REVIEW`  
**Purpose:** Standard assessment instrument executed annually per CIS Safeguard 15.1 to recertify existing third-party vendors and ensure ongoing compliance.

---

## 1. Provider Information & Current Inventory Reference
* **Provider ID:** `SP-____`
* **Vendor Legal Name:** __________________________________
* **Current Assigned Criticality Tier:** [ ] Tier 1  [ ] Tier 2  [ ] Tier 3
* **Appraiso Technical Custodian:** __________________________________
* **Date of Last Annual Review:** __________________________________
* **Date of Current Review:** __________________________________

---

## 2. Scope & Architecture Verification
1. Have the services provided by this vendor changed since the last review?
   - [ ] No changes.
   - [ ] Yes (Describe: _____________________________________________________)
2. Has the data classification or data elements stored/accessed changed?
   - [ ] No changes.
   - [ ] Yes (Describe: _____________________________________________________)
3. Does the vendor still require logical access to Appraiso cloud environments?
   - [ ] Yes, current access level is required and strictly adheres to least privilege.
   - [ ] Access should be revoked or downgraded.
4. Have all unused API keys, service accounts, or user seats been decommissioned?
   - [ ] Yes, verified clean.
   - [ ] Action item logged to prune accounts.

---

## 3. Compliance & Security Verification
* **Current SOC 2 Type II or ISO 27001 Report Attached?**
  - [ ] Yes, report period ending: ____________ (Auditor: ____________)
  - [ ] Exception granted (Rationale: ___________________________________)
* **Were any security breaches or CVE incidents reported by the vendor during the past 12 months?**
  - [ ] No incidents reported.
  - [ ] Incidents reported, remediated, and vetted by Appraiso InfoSec.
* **Has the vendor met contractual SLAs (uptime, support response)?**
  - [ ] Yes, met or exceeded SLA thresholds.
  - [ ] Performance issues documented with corrective action plan.

---

## 4. Recertification Decision & Governance Approval

- [ ] **RECERTIFIED WITHOUT RESERVATION:** Maintain in active inventory.
- [ ] **CONDITIONALLY RECERTIFIED:** Remediation required within 30 days.
- [ ] **DECOMMISSIONING RECOMMENDED:** Initiate vendor phase-out per CIS 15.7.

**Evaluated By:** ___________________________ (Appraiso Cloud Security) Date: ____________  
**Approved By:** ___________________________ (MSXI Data Governance) Date: ____________  
**Inventory Update Applied (`CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv`):** [ ] Done
