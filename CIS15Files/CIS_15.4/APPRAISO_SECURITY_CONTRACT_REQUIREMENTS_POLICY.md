# Appraiso Information Security Standard: Contractual Security Requirements Policy
**Document Identifier:** `POL-SEC-CIS-15.4`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.4: Ensure Service Provider Contracts Include Security Requirements (IG2)**  
**Version:** 1.0  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual  
**Document Custodians:** MSXI Legal & Procurement, Appraiso Cloud Security Officer  

---

## 1. Policy Objective & Scope

In accordance with **CIS Safeguard 15.4 (IG2)**:
> *"Ensure service provider contracts include security requirements. Example requirements may include minimum security program requirements, security incident notification, data protection obligations, regulatory compliance requirements, and right to audit. Review contracts annually, or when significant enterprise changes occur that could impact this Safeguard."*

This standard mandates non-negotiable baseline security terms that MUST be incorporated into all commercial contracts, Master Services Agreements (MSAs), Statements of Work (SOWs), and Data Protection Addenda (DPAs) prior to execution with third-party service providers.

---

## 2. Six Mandatory Contractual Security Clauses

```mermaid
flowchart TD
    Contract["Vendor Contract / DPA Execution"] --> C1["1. Minimum Security Program (SOC 2 / ISO 27001)"]
    Contract --> C2["2. Security Incident Notification (< 24 Hours)"]
    Contract --> C3["3. Data Protection & Encryption (AES-256 / TLS 1.3)"]
    Contract --> C4["4. Regulatory Compliance (GDPR / TISAX / CCPA)"]
    Contract --> C5["5. Right to Audit (Annual Reports / Assessment)"]
    Contract --> C6["6. Data Return & Certified Destruction (30 Days)"]
```

### 1. Minimum Security Program Requirements
* Tier 1 and Tier 2 service providers must maintain a formal, documented information security management system (ISMS) certified to **ISO/IEC 27001** and/or attested via an annual **SOC 2 Type II report** covering Security, Confidentiality, and Availability.
* Service providers must enforce multi-factor authentication (MFA) on all remote and administrative access points.

### 2. Security Incident Notification SLA
* The contract must legally obligate the vendor to notify Appraiso/MSXI Security (`security@msxi.com` / `cloud-security@appraiso.com`) within **24 hours** (or without undue delay) of discovering any confirmed or reasonably suspected security incident impacting Appraiso data, tenant configurations, or infrastructure.

### 3. Data Protection & Encryption Obligations
* Data at rest must be encrypted using AES-256 (or customer-managed encryption keys - CMEK where supported).
* Data in transit must be encrypted using TLS 1.2 minimum (TLS 1.3 preferred) with modern cipher suites.
* Commercial agreements must forbid the vendor from using Appraiso data or vehicle inspection images for secondary commercial purposes, external AI training, or advertising.

### 4. Regulatory Compliance Requirements
* For providers handling European customer or appraiser data: Compliance with **GDPR Article 28** (Data Processing Addendum, Standard Contractual Clauses [SCCs] where international data transfers occur).
* For automotive integrations: Alignment with **TISAX AL3** and OEM cybersecurity requirements.

### 5. Right to Audit & Verification
* Appraiso and MSXI reserve the right to review the vendor's annual independent audit reports (SOC 2 Type II, ISO 27001 certificates, third-party penetration testing executive summaries) annually upon request.

### 6. Data Return and Secure Destruction
* Upon contract termination, the vendor must provide mechanisms for Appraiso to extract all stored data and must permanently crypto-shred all residual copies within **30 calendar days**, providing written confirmation upon request.

---

## 3. Operational Boundaries & Contractual Demarcation

* **Appraiso Direct Contracts:** Appraiso executes and administers contracts directly with Google Cloud Platform, Google Cloud Identity, Firebase, Qdrant Solutions, and Mailgun Technologies.
* **MSXI Corporate Master Contracts:** MSXI Corporate Legal holds the enterprise contracts for **Microsoft Entra ID (MPSA)** and **GitHub Enterprise Cloud**. Appraiso participates under the corporate licensing umbrella and relies on MSXI Legal's enterprise audit terms.

---
*Appraiso Cloud Security Governance • Annual Contractual Standard*
