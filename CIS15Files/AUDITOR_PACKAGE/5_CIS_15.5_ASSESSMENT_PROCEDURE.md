# Appraiso Technical Procedure: Service Provider Assessment & SOC 2 Evaluation
**Document Identifier:** `SOP-SEC-CIS-15.5`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.5: Assess Service Providers (IG2)**  
**Version:** 1.0  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual  
**Document Custodians:** Appraiso Cloud Security Officer & MSXI Third-Party Risk Lead  

---

## 1. Assessment Scope & Objectives

In accordance with **CIS Safeguard 15.5 (IG2)**:
> *"Assess service providers consistent with the enterprise’s service provider management policy. Assessment may include review of SOC 2 Type II reports, ISO/IEC 27001 certifications, penetration test results, or third-party audits. Review assessments annually, or when significant enterprise changes occur that could impact this Safeguard."*

This Standard Operating Procedure (SOP) governs the technical assessment and annual recertification of all third-party cloud infrastructure, identity providers, and SaaS vendors supporting Appraiso.

---

## 2. Assessment Methodology & Workflow

```mermaid
flowchart TD
    A["Annual Assessment Trigger"] --> B["1. Request Independent Audit Reports<br>(SOC 2 Type II, ISO 27001, TISAX)"]
    B --> C["2. Auditor Opinion Inspection<br>(Verify Clean / Unqualified Opinion)"]
    C --> D{"Exceptions or Caveats Noted?"}
    D -- "Yes" --> E["Evaluate Compensating Controls / CAP"]
    D -- "No" --> F["3. Evaluate Complementary User Entity Controls (CUECs)"]
    F --> G["4. Confirm Appraiso In-Scope Implementation<br>(MFA, CMEK, VPC Peering, Secret Storage)"]
    G --> H["5. Issue Formal Recertification Decision<br>(Record in CIS 15.5 Register)"]
```

### Step 1: Evidence Ingestion
* Appraiso collects current independent third-party audit reports (< 12 months from issuance):
  * **SOC 2 Type II Reports** covering Trust Services Criteria (Security, Confidentiality, Availability).
  * **ISO/IEC 27001:2022 Certificates** and scope statements.
  * **TISAX AL3 Assessment Labels** for automotive integrations.
  * **Third-Party External Penetration Testing Executive Summaries**.

### Step 2: Auditor Opinion Analysis
* Security evaluators inspect Section I & II of the SOC 2 report to verify that the independent CPA firm issued an **Unqualified (Clean) Opinion**.
* Any qualified opinion or testing exception requires logging into the *Appraiso Vendor Risk Register* with mandatory compensating controls approved by the Head of Cloud Security.

### Step 3: Complementary User Entity Control (CUEC) Implementation
* Cloud providers operate under shared responsibility. SOC 2 Type II reports specify controls that the user organization (Appraiso) MUST implement to ensure end-to-end security:
  * **Google Cloud CUECs:** Enforcing 2SV/MFA on Google Cloud Identity; configuring Customer-Managed Encryption Keys (CMEK) via Cloud KMS; enabling Uniform Bucket-Level Access and Public Access Prevention.
  * **Microsoft Entra ID CUECs:** Restricting Workload Identity Federation (WIF) token claims to dedicated least-privilege service accounts; enforcing Conditional Access on federated accounts.
  * **GitHub CUECs:** Enforcing branch protection rules on `main`; mandating pull request reviews; storing deployment credentials in encrypted repository secrets.
  * **Qdrant CUECs:** Restricting port 6333 to private VPC internal IP; taking snapshot backups prior to maintenance windows.
  * **Mailgun CUECs:** Storing API keys in Google Secret Manager; enforcing TLS 1.3 on all outgoing API calls.

### Step 4: Annual Recertification Determination
* **APPROVED / RECERTIFIED:** Vendor demonstrates clean independent audit reports and Appraiso has verified all CUECs.
* **CONDITIONALLY APPROVED:** Corrective Action Plan (CAP) required within 30 days.
* **REJECTED / DECOMMISSION:** Initiate offboarding protocol under CIS 15.7.

---
*Appraiso Cloud Security Governance • Annual Assessment Procedure*
