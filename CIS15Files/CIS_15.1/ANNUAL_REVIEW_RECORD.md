# CIS 15.1: Annual Review & Governance Record
## Formal Review Log for Service Provider Management & Inventory (`POL-SEC-CIS-15.1`)

In accordance with **CIS Critical Security Control 15 (Safeguard 15.1)**, the enterprise service provider inventory and management processes must be reviewed and updated **annually**, or when significant enterprise or architectural changes occur that impact this safeguard.

---

### 1. Annual Review & Version Log

| Review Cycle | Version | Review Date | Reviewed By | Role | Outcome / Changes Summary | Next Review Due |
| :---: | :---: | :---: | :---: | :--- | :--- | :---: |
| **Initial 2026 Baseline** | `1.0.0` | November 17, 2026 | Cloud Security Architect & MSXI Data Governance Lead | Appraiso Governance Team | Formal establishment of CIS 15.1 master inventory; cataloged all third-party cloud, identity, and platform vendors including MSXI, Google Cloud Platform, Google Cloud Identity, Firebase Authentication, Microsoft Entra ID, GitHub Enterprise, Qdrant Solutions, and Twilio/SendGrid; verified SOC 2/ISO certifications; linked data classifications to MSXI register. | **November 17, 2027** |

---

### 2. Annual Review Checklist & Verification Items

During each annual review cycle, the Appraiso Security Governance Committee evaluates the following verification items:

| Check Item | Description | 2026 Status | Verified By |
| :--- | :--- | :---: | :--- |
| **1. Inventory Completeness** | Confirm that all third-party vendors, SaaS tools, cloud infrastructure providers, and external APIs are cataloged in `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv`. | **PASS** | Cloud Security |
| **2. Mandatory CIS 15.1 Characteristics** | Validate that all 10 required fields (Name, Address, Contact, Services, Criticality, Data Classification, Info Stored/Accessed, Access Type, Certifications, Owner) are fully populated. | **PASS** | Cloud Security |
| **3. Cloud & Identity Providers** | Verify active governance and configuration over MSXI, GCP Console, Google Cloud Identity, Firebase, and Microsoft Entra ID. | **PASS** | DevOps Lead |
| **4. Third-Party Security Certifications** | Audit valid SOC 2 Type II, ISO/IEC 27001, or equivalent third-party audit reports for all Tier 1 and Tier 2 providers. | **PASS** | MSXI InfoSec |
| **5. Data Classification Alignment** | Cross-reference stored/accessed data against the *MSXI Appraiso Data Classification Register* (Restricted PII, Confidential, Internal). | **PASS** | MSXI Data DPO |
| **6. Workload Identity & SSO Health** | Inspect Google Cloud Workload Identity Federation (`appraiso-msxi-wif`), SAML 2.0 assertions from Entra ID, and GitHub OIDC token bindings. | **PASS** | Platform Eng |
| **7. Decommissioning & Inactive Vendors** | Ensure no deprecated or decommissioned third-party vendors retain active logical access, API keys, or VPC peering routes. | **PASS (0 Lingering)** | Cloud Security |
| **8. Management Boundary & Custody** | Validate custody demarcation: confirmed Entra ID tenant and private GitHub enterprise organization are administered by MSXI Corporate IT, with Appraiso holding repository/WIF consumer access and directly managing GCP Console, Firebase, and VPC services. | **PASS** | DevOps Lead & MSXI InfoSec |

---

### 3. Formal Sign-Off & Approvals

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.1 ANNUAL REVIEW APPROVAL
================================================================================

Review Cycle:          2026-2027 Annual Baseline
Policy Identifier:     POL-SEC-CIS-15.1 (Version 1.0.0)
Effective Date:        November 17, 2026
Next Scheduled Review: November 17, 2027

Lead Sign-Offs:
  [APPROVED] Head of Cloud Security & Compliance    - Nov 17, 2026
  [APPROVED] MSXI Data Governance & Privacy Officer - Nov 17, 2026
  [APPROVED] Lead DevOps & Platform Engineer        - Nov 17, 2026

Status: COMPLIANT & ACTIVELY ENFORCED
================================================================================
```
