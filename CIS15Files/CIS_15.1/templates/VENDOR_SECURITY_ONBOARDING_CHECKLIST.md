# Appraiso Third-Party Service Provider Onboarding Security Checklist
**Template Identifier:** `TMP-SEC-CIS-15.1-ONBOARD`  
**Purpose:** Required pre-procurement security and compliance evaluation form before onboarding any new third-party software, cloud service, or external platform.

---

## 1. Vendor General Information
* **Legal Vendor Name:** __________________________________
* **Corporate Headquarters Address:** __________________________________
* **Website / URL:** __________________________________
* **Primary Business Contact:** __________________________________
* **Security & Incident Response Contact (Email/Phone):** __________________________________
* **Proposed Appraiso Business Owner:** __________________________________
* **Target Integration Date:** __________________________________

---

## 2. Service Description & Architectural Scoping
* **Description of Services Rendered:**
  __________________________________________________________________________________
* **Hosting Model:**
  - [ ] Public Cloud SaaS (Multi-tenant)
  - [ ] Public Cloud SaaS (Single-tenant / Isolated)
  - [ ] Infrastructure-as-a-Service (IaaS)
  - [ ] On-Premise / Self-Hosted Software
* **Appraiso Environments Impacted:**
  - [ ] NPD / Development
  - [ ] QA / Staging
  - [ ] Production (`newaiproject-510015` / `smart-audit-engine-prd`)

---

## 3. Data Sensitivity & Access Requirements
* **Highest Appraiso Data Classification Involved:**
  - [ ] Restricted PII (Customer personal info, phone numbers, dealer personnel data)
  - [ ] Confidential (Vehicle appraisal damage evaluations, pricing formulas, CMEK keys)
  - [ ] Internal (System logs, telemetry, source code)
  - [ ] Public (Marketing materials, public documentation)
* **Specific Data Elements Stored or Accessed:**
  __________________________________________________________________________________
* **Access Integration Method:**
  - [ ] SAML 2.0 Single Sign-On (SSO) via Microsoft Entra ID / Cloud Identity
  - [ ] Workload Identity Federation (WIF) / OIDC
  - [ ] Dedicated Service Account with Least Privilege IAM
  - [ ] HTTPS API Key / OAuth 2.0 (Stored in Google Secret Manager)
  - [ ] Other: __________________________________

---

## 4. Security & Compliance Due Diligence
| Verification Item | Requirement | Vendor Response / Evidence | Attached Proof |
| :--- | :--- | :--- | :---: |
| **SOC 2 Type II** | Current report (< 12 months old) with clean auditor opinion covering Security, Confidentiality, and Availability. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **ISO/IEC 27001** | Valid ISO 27001 certification badge & scope statement. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **Data Residency** | Data stored in `us-central1` or approved US/EU regions complying with MSXI residency mandates. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **Encryption at Rest** | AES-256 encryption across all persistent volumes and databases. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **Encryption in Transit** | Enforced TLS 1.2 or TLS 1.3 across all communication channels. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **Incident SLA** | Contractual obligation to notify Appraiso/MSXI within **24 hours** of a confirmed security incident. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **Business Continuity** | Documented Disaster Recovery (DR) plan with RPO <= 4h, RTO <= 8h. | [ ] Yes [ ] No [ ] N/A | [ ] |
| **Right to Audit** | Clause permitting Appraiso/MSXI security assessment upon notice. | [ ] Yes [ ] No [ ] N/A | [ ] |

---

## 5. Criticality Tiering Determination
Based on Section 5 of `POL-SEC-CIS-15.1`:
- [ ] **Tier 1 (Mission Critical):** Direct operational dependency or stores Restricted PII / Confidential data.
- [ ] **Tier 2 (Operational Dependency):** Required for CI/CD, development, or vector search; 24h recovery tolerance.
- [ ] **Tier 3 (Supporting Service):** Peripheral utility; no direct customer data exposure.

---

## 6. Formal Sign-Off & Approval to Add to CIS 15.1 Inventory

- **Cloud Security Lead Approval:** ___________________________ Date: ____________
- **MSXI Data Governance Approval:** ___________________________ Date: ____________
- **Assigned Provider ID:** `SP-____`
- **Added to `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` Date:** ____________
