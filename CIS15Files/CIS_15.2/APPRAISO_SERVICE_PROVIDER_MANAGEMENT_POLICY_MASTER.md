# Appraiso Master Information Security Standard: Service Provider Management Policy
**Document Identifier:** `POL-SEC-CIS-15.2`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.2: Establish and Maintain a Service Provider Management Policy (IG2)**  
**Version:** 2.0  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual (or upon significant architectural / organizational change)  
**Next Formal Review Date:** November 17, 2027  
**Governance Scope:** Enterprise-wide (Appraiso Google Cloud Environments & MSXI Federated Integrations)  
**Approvals:** MSXI Data Governance Officer, Head of Cloud Security, Lead Platform Engineer  

---

## 1. Executive Summary & Policy Objective

In accordance with **CIS Safeguard 15.2 (IG2)**:
> *"Establish and maintain a service provider management policy. The policy must address the inventory, classification, vetting, security requirements, and decommissioning of service providers. Review the policy annually, or when significant enterprise changes occur that could impact this Safeguard."*

This comprehensive policy establishes mandatory security, operational, and legal governance across the entire lifecycle of all third-party service organizations, hyper-scale cloud providers, platform-as-a-service utilities, and identity federation partners supporting the **Appraiso AI Vehicle Appraisal Platform**.

---

## 2. The Five Mandatory Lifecycle Pillars

```mermaid
flowchart LR
    A["<b>1. Inventory</b><br>(CIS 15.1)<br>Catalog all vendors"] --> B["<b>2. Classification</b><br>(CIS 15.3)<br>Score risk & tiers"]
    B --> C["<b>3. Vetting</b><br>(CIS 15.5)<br>Audit SOC 2 & ISO"]
    C --> D["<b>4. Security Contracts</b><br>(CIS 15.4)<br>Enforce SLAs & DPAs"]
    D --> E["<b>5. Decommissioning</b><br>(CIS 15.7)<br>Revoke access & shred"]
```

### Pillar 1: Centralized Inventory Governance (CIS 15.1)
* Appraiso maintains an authoritative, machine-readable inventory (`CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv`) capturing legal entity names, physical addresses, emergency security contacts, services rendered, criticality tiers, data classifications, stored data types, logical access methods, compliance certifications, and internal technical custodians.
* Shadow IT and uninventoried cloud or SaaS services are strictly prohibited.

### Pillar 2: Risk-Based Classification & Criticality Tiering (CIS 15.3)
* Every service provider is classified into one of three operational criticality tiers based on data sensitivity, operational dependency, and network access scope:
  * **Tier 1 (Mission Critical):** Live cloud hosting, identity platforms, or systems handling customer PII / confidential damage valuations (e.g., Google Cloud Platform, MSXI, Google Cloud Identity, Firebase, Microsoft Entra ID).
  * **Tier 2 (Operational Dependency):** Code repositories, container registries, vector indexing engines (e.g., GitHub Enterprise, Qdrant Solutions).
  * **Tier 3 (Supporting Service):** Peripheral communications and non-PII SaaS utilities (e.g., Mailgun Technologies).

### Pillar 3: Vetting & Due Diligence Standards (CIS 15.5)
* Before onboarding and on an annual basis, every Tier 1 and Tier 2 provider must undergo rigorous due diligence:
  * Mandatory verification of **SOC 2 Type II reports** (< 12 months old) covering Security, Confidentiality, and Availability.
  * Validation of current **ISO/IEC 27001:2022** and **TISAX AL3** certification scopes.
  * Analysis of Complementary User Entity Controls (CUECs) to ensure Appraiso fulfills client-side control obligations.

### Pillar 4: Contractual Security & Compliance Requirements (CIS 15.4)
* All service provider agreements and Data Protection Addenda (DPAs) must incorporate enforceable security commitments:
  * **24-Hour Security Incident Notification:** Contractual obligation to notify Appraiso/MSXI InfoSec within 24 hours of any confirmed security compromise.
  * **Encryption Enforced:** Mandatory AES-256 at rest and TLS 1.3 in transit.
  * **Right to Audit:** Explicit authorization for Appraiso or designated third-party auditors to inspect security documentation.
  * **Data Return and Deletion:** Strict terms guaranteeing return or irreversible destruction of enterprise data within 30 days of contract termination.

### Pillar 5: Secure Decommissioning & Offboarding (CIS 15.7)
* Upon contract expiration, discontinuation, or vendor substitution:
  * Immediate revocation of all logical access, IAM bindings, and Workload Identity Federation trusts.
  * Immediate deletion and rotation of API keys stored in Google Secret Manager.
  * Formal data wipe confirmation and Certificate of Destruction issuance.

---

## 3. Operational Boundaries & Custody Separation

Appraiso formally documents the administrative division of responsibility:

| Domain | In-Scope Services | Management & Custody Boundary | Appraiso Team Scope | MSXI Corporate Scope |
| :--- | :--- | :--- | :--- | :--- |
| **In Our Hands** | GCP Console, Cloud Run, Cloud SQL, GCS, Cloud Identity project IAM, Firebase Auth, Qdrant VPC, Mailgun API | **Directly Managed** | Full project ownership, IAM role assignment, CMEK key management, VPC firewall rules. | Parent billing account container & governance. |
| **Corporate Managed** | Microsoft Entra ID (Azure AD), GitHub Private Organization, MSXI Dealer Business Portal | **MSXI Corporate Managed** | **No tenant admin.** Consumes federated tokens via GCP WIF pool `appraiso-msxi-wif`; repository developer access. | Owns Entra ID tenant, Conditional Access, directory users, GitHub org policies, and enterprise licensing. |

---

## 4. Annual Governance Review & Trigger Cadence

* **Annual Review:** This policy must be formally reviewed, revised if necessary, and re-approved by the Appraiso Cloud Security Officer and MSXI Data Governance Committee every 12 calendar months.
* **Event-Triggered Review:** Mandatory off-cycle review within 14 business days upon:
  1. Material change in third-party architecture or adoption of new hyper-scale cloud providers.
  2. Disclosure of a critical vulnerability or security incident involving an active vendor.
  3. Regulatory or legal mandate updates (GDPR, TISAX, SOC 2).

---

## 5. Roles and Responsibilities (RACI Matrix)

| Operational Activity | MSXI Data Governance | Head of Cloud Security | Lead DevOps Engineer | Database Administrator |
| :--- | :---: | :---: | :---: | :---: |
| Inventory Maintenance (`CIS 15.1`) | Accountable | Responsible | Consulted | Informed |
| Policy Administration (`CIS 15.2`) | Accountable | Responsible | Consulted | Informed |
| Criticality Tiering (`CIS 15.3`) | Responsible | Accountable | Consulted | Consulted |
| Contractual Clauses (`CIS 15.4`) | Accountable | Consulted | Informed | Informed |
| Annual Assessments (`CIS 15.5`) | Accountable | Responsible | Consulted | Informed |
| SLA & Incident Monitoring (`CIS 15.6`) | Informed | Accountable | Responsible | Consulted |
| Secure Decommissioning (`CIS 15.7`) | Informed | Accountable | Responsible | Responsible |

---
*Governed under Appraiso Cloud Security & MSXI Enterprise Compliance Standards*
