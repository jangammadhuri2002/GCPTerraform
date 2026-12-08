# Appraiso Information Security Methodology: Service Provider Classification & Tiering
**Document Identifier:** `MET-SEC-CIS-15.3`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.3: Classify Service Providers (IG2)**  
**Version:** 1.0  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual  
**Document Custodians:** MSXI Data Governance & Appraiso Cloud Security Team  

---

## 1. Classification Objective & Framework

In accordance with **CIS Safeguard 15.3 (IG2)**:
> *"Classify service providers. Classification consideration may include one or more of the following: type of data handled or accessed, criticality to enterprise business operations, whether they are a critical dependency, whether they have physical or logical access to the enterprise, and the extent of that access. Review the classification annually, or when significant enterprise changes occur that could impact this Safeguard."*

This methodology establishes a rigorous mathematical model to evaluate third-party risk and assign every service organization to an objective criticality tier.

---

## 2. Quantitative Scoring Formula

Each provider is scored across four weighted dimensions on a 1.0 to 5.0 scale:

$$\text{Composite Risk Score} = (D \times 0.35) + (C \times 0.35) + (K \times 0.15) + (A \times 0.15)$$

Where:
* **$D$ = Data Sensitivity Score (Weight: 35%)**
  * `5.0`: Restricted PII, customer credentials, financial appraisals, CMEK master keys.
  * `4.0`: Confidential corporate directory data, employee UPNs, appraisal metadata.
  * `3.0`: Internal source code, Terraform IaC blueprints, build artifacts.
  * `2.0`: Mathematical vector embeddings (no PII), ephemeral telemetry.
  * `1.0`: Public data, static assets, marketing content.
* **$C$ = Operational Criticality Score (Weight: 35%)**
  * `5.0`: Outage directly halts customer appraisal processing within < 15 minutes.
  * `4.0`: Outage blocks deployments or vector search; workaround possible for < 4 hours.
  * `3.0`: Outage impacts internal developer productivity; live production remains unaffected.
  * `2.0`: Outage impacts non-blocking notifications; messages queue for retry.
  * `1.0`: Peripheral utility with negligible impact.
* **$K$ = Critical Dependency / Replaceability Score (Weight: 15%)**
  * `5.0`: Irreplaceable proprietary platform or single cloud foundation (e.g., GCP, MSXI).
  * `4.0`: Migration requires > 30 days of architectural refactoring.
  * `3.0`: Standard enterprise product replaceable within 14 days.
  * `2.0`: Commodity API easily rerouted to alternative provider (e.g., Mailgun -> SendGrid).
  * `1.0`: Readily hot-swappable tool.
* **$A$ = Logical Access Extent Score (Weight: 15%)**
  * `5.0`: Root/Admin logical access across entire infrastructure (e.g., GCP project owner).
  * `4.0`: Enterprise SSO identity provider with wide IAM mapping (e.g., Entra ID, Cloud Identity).
  * `3.0`: Repository maintainer access and CI/CD secret execution (e.g., GitHub).
  * `2.0`: Scoped API key with restricted least-privilege endpoints (e.g., Mailgun, Qdrant VPC).
  * `1.0`: Zero direct access to internal cloud networks.

---

## 3. Tier Allocation Thresholds

| Composite Score Range | Criticality Tier | Governance & Security Mandates |
| :---: | :--- | :--- |
| **4.00 – 5.00** | **Tier 1 (Mission Critical)** | Mandatory annual SOC 2 Type II / ISO 27001 audit; 99.95%+ uptime SLA; 24-hr breach notification clause; MFA/WIF federation; 24/7 emergency incident escalation. |
| **2.50 – 3.99** | **Tier 2 (Operational Dependency)** | Annual certification review; least privilege IAM scoping; encrypted secret storage; daily disaster recovery snapshots. |
| **1.00 – 2.49** | **Tier 3 (Supporting Service)** | Standard terms of service; TLS 1.3 transit encryption; API keys managed in Google Secret Manager. |

---

## 4. Operational Boundaries Mapping

Classification scoring explicitly factors in the **management boundary**:
* **Directly Managed:** Appraiso possesses full technical control to enforce security configurations (GCP, Firebase, Cloud Identity, Qdrant, Mailgun).
* **MSXI Corporate Managed:** Appraiso does not control upstream tenant policies; risk is mitigated through **Google Cloud Workload Identity Federation (WIF)**, attribute condition filtering, and repository branch protection (Microsoft Entra ID, GitHub Enterprise).

---
*Appraiso Cloud Security Governance • Annual Classification Standard*
