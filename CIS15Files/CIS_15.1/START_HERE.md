# CIS Safeguard 15.1: Service Provider Management & Master Inventory
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.1: Establish and Maintain an Inventory of Service Providers (IG1)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD) and External Federated Platforms

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies the master service provider inventory CSV, mandatory schema columns, third-party provider coverage, formal policy documentation, and annual review signoffs, automatically generating the auditor CSV, Word doc, and HTML report:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.1\scripts\verify_repo_service_provider_baseline.ps1"
```

### 2. Run Live / IaC Service Provider Interrogation Audit
Interrogates your live GCP project APIs, Workload Identity Federation (WIF) pools (`appraiso-msxi-wif`), Firebase project linkages, and IAM federation bindings:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.1\scripts\audit_cis_15_1_live_providers.ps1" -ProjectId "newaiproject-510015"
```
*(Add `-DryRun` to inspect local Terraform configurations without active network authentication).*

### 3. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time inventory and evidence tables:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.1\generate_cis15_1_standalone_doc.py"
```

---

## 📁 CIS 15.1 Artifacts Directory Map

```text
CIS15Files/
├── README.md                                          # 🗺️ CIS Control 15 master governance roadmap
└── CIS_15.1/
    ├── START_HERE.md                                  # 🌟 This master implementation & auditor guide
    ├── CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv        # 📋 Authoritative Master Inventory (all 10 CIS-mandated fields)
    ├── APPRAISO_SERVICE_PROVIDER_MANAGEMENT_POLICY.md # 📜 Formal Policy & SOP (POL-SEC-CIS-15.1)
    ├── ANNUAL_REVIEW_RECORD.md                        # ✍️ Formal annual review signoff for 2026-2027
    ├── CIS_15_1_AUDITOR_EVIDENCE.csv                  # 📊 Generated auditor-ready compliance proof (8/8 Pass)
    ├── Appraiso_CIS_15.1_Service_Provider_Inventory_and_Management.docx # 📄 Executive Word document
    ├── Appraiso_CIS_15.1_Service_Provider_Inventory_and_Management.html # 🌐 Printable HTML audit report
    ├── generate_cis15_1_standalone_doc.py             # ⚙️ Python document generator
    ├── templates/
    │   ├── VENDOR_SECURITY_ONBOARDING_CHECKLIST.md    # 📝 Intake vetting form for prospective vendors
    │   └── ANNUAL_VENDOR_REVIEW_TEMPLATE.md           # 📝 Annual vendor recertification checklist
    └── scripts/
        ├── verify_repo_service_provider_baseline.ps1  # 🛠️ Automated offline compliance auditor
        └── audit_cis_15_1_live_providers.ps1          # 🛠️ Live GCP & Identity federation auditor
```

---

## 🔍 In-Scope Third-Party Service Providers Deep Dive & Management Boundaries

A critical requirement of CIS Safeguard 15.1 governance is establishing the **management boundary**—identifying what is directly administered by our Appraiso cloud engineering team versus what is administered by MSXI Corporate Enterprise IT:

| Platform | Management Boundary | Administrative Scope & Ownership |
| :--- | :--- | :--- |
| **Google Cloud Platform (GCP)** | **Directly Managed (In Our Hands)** | Appraiso team holds direct console and project admin rights over Cloud Run, Cloud SQL, Storage, KMS, and Secret Manager. |
| **Google Firebase** | **Directly Managed (In Our Hands)** | Appraiso team holds direct project admin rights over mobile client authentication, SMS verification, and FCM. |
| **Microsoft Entra ID** | **MSXI Corporate Managed** | **Not in our hands.** MSXI Corporate IT owns and administers the tenant, users, and licenses. Appraiso only configures the GCP Workload Identity Federation (WIF) relying party pool. |
| **GitHub Enterprise** | **MSXI Corporate Managed** | **Private enterprise org owned by MSXI Corporate.** Appraiso engineers have repository maintainer access to build code, create PRs, and run CI/CD workflows. |
| **Qdrant Vector DB** | **Directly Managed (In Our Hands)** | Deployed and operated by Appraiso team inside our private GCP VPC. |
| **Mailgun Technologies** | **Directly Managed (In Our Hands)** | Transactional email API key generated and secured in Google Secret Manager (`mailgun-api-key`). |

---

### 1. MSX International (MSXI) — Parent Enterprise Partner (`SP-01`)
* **Management Boundary:** **MSXI Corporate Managed**
* **Services Rendered:** Business workflow portals, automotive dealership integration, OEM inspection report distribution, and corporate governance oversight.
* **Criticality Tier:** **Tier 1 (Mission Critical)**
* **Data Classification Handled:** Restricted PII (dealership staff names, emails) & Confidential (vehicle valuations, OEM inspection matrices).
* **Access Type:** Logical HTTPS API, MSXI Portal, SAML 2.0 Single Sign-On federation.
* **Compliance Proof:** ISO/IEC 27001, SOC 2 Type II, TISAX AL3 (Automotive Information Security Assessment Exchange).

### 2. Google Cloud Platform (GCP Console & Core Cloud Workloads) (`SP-02`)
* **Management Boundary:** **Directly Managed (In Our Hands)** — Full administrative control over target projects (`newaiproject-510015`), Cloud Run, Cloud SQL, Storage, CMEK KMS, and IAM service accounts.
* **Services Rendered:** Core hyperscale PaaS/IaaS infrastructure hosting Cloud Run (`appraiso-backend-api`), Cloud SQL for SQL Server (`appraiso-sql-prod`), Cloud Storage evidence buckets, Secret Manager, Cloud KMS, and Cloud Monitoring/Logging.
* **Criticality Tier:** **Tier 1 (Mission Critical)**
* **Data Classification Handled:** Restricted PII & Confidential appraisal video/photo evidence, CMEK encryption keys, database records.
* **Access Type:** GCP Console HTTPS, gcloud SDK via IAM Workload Identity Federation, Private Service Access.
* **Compliance Proof:** SOC 1/2/3, ISO/IEC 27001/27017/27018, FedRAMP High, PCI-DSS Level 1.

### 3. Google Cloud Identity (`SP-03`)
* **Management Boundary:** **Directly Managed (In Our Hands)** — Appraiso administers project-level IAM bindings and service account authorizations.
* **Services Rendered:** Enterprise directory services, user identity lifecycle, Role-Based Access Control (RBAC), Context-Aware Access, and mandatory 2-Step Verification (2SV/MFA) enforcement for cloud engineers.
* **Criticality Tier:** **Tier 1 (Mission Critical)**
* **Data Classification Handled:** Confidential administrative user credentials, MFA tokens, session metadata, directory profiles.
* **Access Type:** SAML 2.0, SCIM Directory Sync, OAuth 2.0 OpenID Connect, Google Admin Console.
* **Compliance Proof:** SOC 2/3, ISO 27001, ISO 27018, FedRAMP High.

### 4. Google Firebase (Authentication & App Services) (`SP-04`)
* **Management Boundary:** **Directly Managed (In Our Hands)** — Full administrative control over Firebase auth policies, client SDK keys, and push notifications.
* **Services Rendered:** Dealership mobile and web application client authentication, JSON Web Token (JWT) issuance, SMS OTP phone verification, Firebase Hosting, and Firebase Cloud Messaging (FCM) dispatch notifications.
* **Criticality Tier:** **Tier 1 (Mission Critical)**
* **Data Classification Handled:** Restricted PII (dealership user phone numbers, login emails, FCM device push tokens).
* **Access Type:** HTTPS REST / Firebase Client SDKs (iOS/Android/Web) with OAuth 2.0 OpenID Connect.
* **Compliance Proof:** SOC 1/2/3, ISO 27001, GDPR Compliant.

### 5. Microsoft Entra ID (MSXI Corporate Identity) (`SP-05`)
* **Management Boundary:** **MSXI Corporate Managed (Not in Our Hands)** — Administered exclusively by MSXI Corporate IT. Appraiso does not manage Entra users or licenses. Appraiso's boundary is strictly the GCP Workload Identity Federation pool (`appraiso-msxi-wif`) which validates incoming Entra tokens.
* **Services Rendered:** MSXI corporate identity provider; Single Sign-On (SSO) authority; federated token exchange to Google Cloud via Workload Identity Federation (WIF) pool `appraiso-msxi-wif`.
* **Criticality Tier:** **Tier 1 (Mission Critical)**
* **Data Handled:** Confidential corporate user principal names (UPNs), active directory groups, SAML assertions.
* **Access Type:** SAML 2.0 / OIDC token exchange via GCP Workload Identity Federation.
* **Compliance Proof:** SOC 1/2/3, ISO/IEC 27001, FedRAMP High, CSA STAR Level 2.

### 6. GitHub Enterprise (MSXI Private Organization) (`SP-06`)
* **Management Boundary:** **MSXI Corporate Managed (Private Enterprise Organization)** — Organization owned and licensed by MSXI Corporate. Appraiso team holds repository-level write/maintainer access for code deployment, PR reviews, and GitHub Actions workflows.
* **Services Rendered:** Source code version control, software supply chain security, Dependabot vulnerability alerts, Trivy container image scanning pipelines, and GitHub Actions CI/CD deployment automation.
* **Criticality Tier:** **Tier 2 (Operational Dependency)**
* **Data Handled:** Confidential source code, Terraform IaC infrastructure manifests, encrypted repository secrets.
* **Access Type:** HTTPS, Git SSH, GitHub Actions OIDC federation with Google Cloud WIF.
* **Compliance Proof:** SOC 1/2 Type II, ISO/IEC 27001, FedRAMP Tailored.

### 7. Qdrant Solutions GmbH (`SP-07`)
* **Services Rendered:** AI vector database engine distribution running containerized in private VPC (`qdrant-*-vm`) for ultra-low-latency similarity search of multimodal vehicle damage embeddings.
* **Criticality Tier:** **Tier 2 (Operational Dependency)**
* **Data Handled:** Internal dense numerical vector embeddings (768/1536-dimensional float arrays); zero customer PII stored.
* **Access Type:** Private VPC internal IP only; gRPC and REST on port 6333 (no public internet exposure).
* **Compliance Proof:** SOC 2 Type II Certified, GDPR Compliant, ISO 27001.

### 8. Mailgun Technologies Inc. (Sinch) (`SP-08`)
* **Management Boundary:** **Directly Managed (In Our Hands)** — Appraiso provisions and rotates the API key in Google Secret Manager under secret ID `mailgun-api-key`.
* **Services Rendered:** Transactional email engine delivering automated vehicle appraisal completion alerts, inspection status updates, and summary PDF links to dealership managers.
* **Criticality Tier:** **Tier 3 (Supporting Service)**
* **Data Handled:** Restricted PII (dealership manager email addresses, mobile numbers) and appraisal job reference numbers.
* **Access Type:** HTTPS REST API over TLS 1.3 with API keys secured in Google Secret Manager (`mailgun-api-key`).
* **Compliance Proof:** SOC 2 Type II, ISO 27001, HIPAA Eligible, GDPR Compliant.

---

## 📊 Summary of Compliance Evidence for Auditors

| Control ID | Requirement | Target Evidence File | Status | Verification Summary |
| :--- | :--- | :--- | :---: | :--- |
| **CIS-15.1-INV-1** | Formal Inventory Catalog | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | **COMPLIANT** | All 10 mandatory CIS-mandated columns populated across 8 vendors. |
| **CIS-15.1-POL-2** | Governance Policy & SOP | `APPRAISO_SERVICE_PROVIDER_MANAGEMENT_POLICY.md` | **COMPLIANT** | Policy POL-SEC-CIS-15.1 with 3-tier criticality model and review triggers. |
| **CIS-15.1-GOV-3** | Annual Governance Review | `ANNUAL_REVIEW_RECORD.md` | **COMPLIANT** | Signed off for 2026-2027 by Cloud Security, MSXI Governance, and DevOps Lead. |
| **CIS-15.1-IDP-4** | Identity Providers Cataloged | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | **COMPLIANT** | Cloud Identity, Firebase, and Entra ID fully documented with WIF/SAML. |
| **CIS-15.1-CLD-5** | Core Cloud Infrastructure | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | **COMPLIANT** | Google Cloud Platform documented with 99.99% SLAs and SOC 2/ISO reports. |
| **CIS-15.1-ENT-6** | Enterprise Automotive Partner | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | **COMPLIANT** | MSXI parent integration documented with TISAX AL3 and dealer portal. |
| **CIS-15.1-DAT-7** | Data Classification Mapping | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | **COMPLIANT** | Stored/accessed data classified per MSXI Data Classification Register. |
| **CIS-15.1-VET-8** | Security Certifications | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | **COMPLIANT** | SOC 2 Type II, ISO 27001, and GDPR verified across Tier 1 & Tier 2 providers. |

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.1 MASTER BASELINE APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
Policy Identifier:     POL-SEC-CIS-15.1
Approval Authority:    Head of Cloud Security, MSXI Data Governance Officer, Lead DevOps Engineer
Audit Baseline Status: 100% COMPLIANT (8/8 Controls Verified)
================================================================================
```
