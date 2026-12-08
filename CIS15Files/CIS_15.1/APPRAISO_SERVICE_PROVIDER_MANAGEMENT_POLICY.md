# Appraiso Information Security Standard: Service Provider Management Policy & Inventory Governance
**Document Identifier:** `POL-SEC-CIS-15.1`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.1: Establish and Maintain an Inventory of Service Providers (IG1)**  
**Version:** 2.0 (Full 13-Provider Architecture Baseline)  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual (or upon significant architectural / organizational change)  
**Next Formal Review Date:** November 17, 2027  
**Document Custodian:** Appraiso Cloud Security & Compliance Team  
**Executive Approvers:** MSXI Data Governance Officer, Head of Cloud Security, Lead Platform Engineer  

---

## 1. Purpose & Control Objective

The purpose of this standard is to establish, govern, and systematically maintain a centralized, auditable inventory of all third-party service providers, cloud infrastructure vendors, AI foundation platforms, machine learning services, SaaS providers, and identity providers supporting the **Appraiso AI Vehicle Appraisal Platform**.

In accordance with **CIS Safeguard 15.1 (IG1)**:
> *"Establish and maintain an inventory of service providers. The inventory is to list all known service providers, include characteristics such as name, address, contact information, services provided, criticality, data classification, and classification of information stored or accessed by the provider. Review the inventory annually, or when significant enterprise changes occur that could impact this Safeguard."*

Third-party dependencies represent potential vectors for operational downtime, supply chain compromise, and unauthorized data disclosure. This policy guarantees comprehensive visibility, risk-tiered classification, clear organizational ownership, and enforceable compliance standards across all external service providers.

---

## 2. Regulatory & Compliance Framework Alignment

This policy and its corresponding inventory satisfy the mandatory compliance requirements across multiple regulatory frameworks:

| Framework | Control / Standard | Requirement Description |
| :--- | :--- | :--- |
| **CIS Controls v8** | **Safeguard 15.1 (IG1)** | Establish and Maintain an Inventory of Service Providers. |
| **SOC 2 Type II** | **CC9.2 / CC3.2** | Third-party vendor risk assessment, oversight, and monitoring of critical service organizations. |
| **ISO/IEC 27001:2022** | **A.5.19 & A.5.20** | Information security in supplier relationships and addressing supplier agreements. |
| **GDPR** | **Article 28 & 30** | Processor contracts, records of processing activities, and data transfer safeguards. |
| **NIST SP 800-53 r5** | **SA-9 & SR-3** | External System Services & Supply Chain Risk Management Plans. |
| **TISAX (Automotive)** | **AL3 / VDA ISA** | Protection of automotive supplier data, prototype handling, and third-party interconnection security. |

---

## 3. Mandatory Service Provider Inventory Characteristics

To satisfy CIS Safeguard 15.1, the master inventory (`CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv`) MUST track the following eleven mandatory characteristics for every external service provider:

1. **Provider Name & Entity Identifier:** Formal legal business name and internal Provider ID (e.g., `SP-01` through `SP-13`).
2. **Management Boundary & Custody:** Clear allocation of administrative authority:
   - **Directly Managed (In Our Hands):** Appraiso Cloud Team holds full console admin, project owner, or service administrative rights (e.g., Google Cloud Platform, Google Cloud Vertex AI, Google Cloud Document AI, Google Firebase, Google Cloud Identity, Qdrant VPC instance, Mailgun API credential in Secret Manager).
   - **MSXI Corporate Managed:** Upstream enterprise services owned and administered by MSXI Corporate IT (e.g., Microsoft Entra ID corporate tenant, MSXI enterprise platform, MSXI private GitHub Enterprise organization, Microsoft Graph API). Appraiso does *not* administer the upstream tenant; Appraiso operates as a relying party, WIF consumer, or repository collaborator.
   - **External SaaS / Client Browser CDN:** Edge CDN and stateless rendering endpoints consumed directly by the client browser (e.g., jsDelivr CDN for static JS libraries, UI Avatars for initials rendering). Zero customer data or PII stored.
3. **Headquarters / Physical Address:** Official corporate registered office address.
4. **Primary Security & Technical Contact:** Dedicated security alert email, support portal, and 24/7 incident hotline.
5. **Services Provided:** Granular specification of cloud, AI foundation, OCR, platform, identity, or database services rendered.
6. **Criticality Tier:** Operational dependency rating (Tier 1 Mission Critical, Tier 2 Operational Dependency, Tier 3 Supporting Service).
7. **Data Classification Handled:** Highest sensitivity tier handled according to the *Appraiso Data Classification Register* (`Restricted PII`, `Confidential`, `Internal`, `Public`).
8. **Classification of Information Stored or Accessed:** Exhaustive catalog of specific data types stored or processed (e.g., appraisal damage photos, dealer credentials, vector embeddings).
9. **Logical & Physical Access Method:** Connection mechanism (e.g., GCP Console HTTPS, SAML 2.0 SSO, OIDC WIF Federation, private VPC IP, REST/gRPC API).
10. **Independent Security Certifications:** Verified third-party audit reports (SOC 2 Type II, ISO/IEC 27001, FedRAMP, TISAX, GDPR).
11. **Internal Custodian & Annual Review Cadence:** Designated Appraiso technical owner, last review date, and next review milestone.

---

## 3.1 Operational Boundaries & Shared Responsibility Matrix

A foundational principle of Appraiso's third-party risk management is the strict demarcation between **Directly Managed Platforms** (in our hands), **MSXI Corporate-Managed Platforms** (upstream private enterprise infrastructure where we hold access), and **External Client Utilities**:

```mermaid
flowchart TD
    subgraph MSXI_Corp["MSXI Corporate IT Enterprise Domain (Parent Controlled)"]
        Entra["Microsoft Entra ID (Azure AD)<br><i>Tenant Admin: MSXI IT<br>Appraiso: Consumer via WIF</i>"]
        GH["GitHub Private Enterprise Org<br><i>Org Admin: MSXI IT<br>Appraiso: Repo Access</i>"]
        Portal["MSXI Automotive Enterprise Platform<br><i>Admin: MSXI InfoSec</i>"]
        MSGraph["Microsoft Graph API<br><i>Profile Endpoint: /v1.0/me</i>"]
    end

    subgraph Appraiso_GCP["Appraiso Direct Control Domain (In Our Hands)"]
        WIF["GCP Workload Identity Federation<br>(appraiso-msxi-wif)"]
        GCP["GCP Console & Core Cloud Run / Cloud SQL<br><i>Full Project Admin: Appraiso Team</i>"]
        Vertex["Google Cloud Vertex AI<br><i>LLM & Embedding Inference</i>"]
        DocAI["Google Cloud Document AI<br><i>Managed OCR Processing</i>"]
        Firebase["Google Firebase Auth & App Services<br><i>Project Admin: Appraiso Team</i>"]
        Identity["Google Cloud Identity<br><i>Super Admin & 2SV Enforced</i>"]
        Qdrant["Qdrant Vector DB on Private GCE VPC<br><i>Admin: Appraiso AI Team</i>"]
        Mailgun["Mailgun Email Dispatch API<br><i>Secret Manager: mailgun-api-key</i>"]
    end

    subgraph Client_CDN["External Client Browser Delivery (Stateless)"]
        jsDelivr["jsDelivr CDN (ProspectOne)<br><i>heic2any & xlsx (SRI Hashed)</i>"]
        UIAvatars["UI Avatars API<br><i>Initials Fallback Generator</i>"]
    end

    Entra -- "Federated SAML / OIDC Claims" --> WIF
    GH -- "OIDC Actions Token" --> WIF
    WIF --> GCP
    Firebase --> GCP
    Portal <-- "Appraisal REST APIs" --> GCP
    MSGraph <-- "MSAL User Profile Token" --> GCP
    GCP --> Vertex
    GCP --> DocAI
```

| Platform | Administrative Authority | Appraiso Team Rights & Scope | MSXI Corporate Scope & Responsibility |
| :--- | :--- | :--- | :--- |
| **Google Cloud Platform (GCP)** | **Appraiso Direct Control** | Full Project Admin; IAM policy; Cloud Run; Cloud SQL; Storage; CMEK keys. | Provides billing account parent container; cross-org oversight. |
| **Google Cloud Vertex AI** | **Appraiso Direct Control** | Full Admin: IAM roles, LLM inference endpoints (`@ai-sdk/google-vertex`), multimodal embeddings. | Google managed infrastructure and foundation model weight isolation. |
| **Google Cloud Document AI** | **Appraiso Direct Control** | Full Admin: Document AI processor configuration, IAM access (`@google-cloud/documentai`). | Google managed OCR pipeline security, parser isolation, zero-retention training. |
| **Google Firebase** | **Appraiso Direct Control** | Full Project Admin; Auth token settings; SMS verification; FCM notification dispatch. | None (Appraiso product specific). |
| **Google Cloud Identity** | **Appraiso Direct Control** | Super Admin: User directory lifecycle, RBAC assignments, 2SV/MFA enforcement. | Google directory backend infrastructure and SAML SSO endpoints. |
| **Microsoft Entra ID** | **MSXI Corporate Managed** | **No tenant admin.** Consumes federated identity claims via GCP WIF (`appraiso-msxi-wif`). | Owns Entra ID tenant, Conditional Access policies, directory users, MFA enforcement. |
| **MSX International (MSXI)** | **MSXI Corporate Managed** | Consumes dealership appraisal workflow data via enterprise API; enforces TLS 1.3 data exchange. | Owns OEM dealership reporting systems, enterprise data exchange portal, and TISAX AL3 posture. |
| **GitHub Enterprise** | **MSXI Corporate Managed** | **Repo-level access.** Appraiso engineers push code, create PRs, and run CI/CD Actions workflows. | Owns private GitHub enterprise organization, enterprise billing, SAML SSO integration, and org audit logs. |
| **Qdrant Vector DB** | **Appraiso Direct Control** | Full operational control of containerized instance within private GCP VPC (port 6333). | Qdrant Solutions GmbH provides container releases and enterprise support subscription. |
| **Mailgun Email API (Sinch)** | **Appraiso Direct Control** | API key generation and credential lifecycle managed in Google Secret Manager (`mailgun-api-key`). | Mailgun delivers transactional appraisal emails with TLS 1.3 and enforces SOC 2 data protection. |
| **Microsoft Graph API** | **MSXI Corporate Managed** | Frontend consumes delegated profile endpoint (`/v1.0/me`) via MSAL tokens for user display. | Microsoft manages Graph API endpoints, Entra ID token validation, and OAuth consent scopes. |
| **jsDelivr (CDN)** | **External SaaS / Client CDN** | Frontend fetches client-side utilities (`heic2any` image converter, `xlsx` export) with SRI hashes. | jsDelivr Multi-CDN provides edge cached static JavaScript with zero data collection. |
| **UI Avatars** | **External SaaS / Client API** | Frontend loads initials-based fallback avatars via HTTPS GET query string (`?name=First+Last`). | Stateless HTTP edge service generates fallback avatar SVG/PNG; zero PII retained. |

---

## 4. Appraiso Core Third-Party Service Provider Ecosystem (13 Verified Services)

The Appraiso ecosystem relies on thirteen verified third-party platforms, AI foundation engines, and services, detailed below:

### 4.1 Google Cloud Platform (GCP Console & Core Cloud Infrastructure) (`SP-01`)
* **Role & Function:** Core hyper-scale cloud hosting infrastructure. Hosts Appraiso Cloud Run serverless backend API (`appraiso-backend-api`), Cloud SQL databases (`appraiso-sql-prod`), Cloud Storage evidence buckets (`appraiso-evidence-*`), Google Secret Manager, Cloud KMS, and Cloud Logging/Monitoring.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Appraiso platform engineers hold full administrative and project ownership privileges within the GCP Console and IAM hierarchy for target projects (`newaiproject-510015`).
* **Criticality:** **Tier 1 (Mission Critical)**
* **Data Handled:** Restricted PII, Confidential appraisal photos/videos, internal audit logs, cryptographic CMEK keys, and runtime secrets.
* **Compliance Posture:** SOC 1/2/3, ISO/IEC 27001/27017/27018, FedRAMP High, PCI-DSS Level 1.

### 4.2 Google Cloud Vertex AI / AI Platform (`SP-02`)
* **Role & Function:** Managed AI foundation platform providing LLM inference (`@ai-sdk/google-vertex`, `@google-cloud/aiplatform`) and multimodal vehicle damage embedding generation for audit analysis.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Administered directly via GCP IAM and API endpoints.
* **Criticality:** **Tier 1 (Mission Critical)**
* **Data Handled:** Vehicle damage descriptions, valuation queries, prompt reasoning, AI audit embeddings.
* **Compliance Posture:** SOC 1/2/3, ISO/IEC 27001/27017/27018, FedRAMP High, HIPAA.

### 4.3 Google Cloud Document AI (`SP-03`)
* **Role & Function:** Managed OCR and machine learning service (`@google-cloud/documentai`) used for processing, reading, and automated vehicle title, inspection, and appraisal paperwork classification.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Administered directly via Document AI processor configs and IAM roles.
* **Criticality:** **Tier 2 (Operational Dependency)**
* **Data Handled:** Vehicle title scans, bill of sale paperwork, dealer inspection forms, OCR text extracted from vehicle documentation.
* **Compliance Posture:** SOC 1/2/3, ISO/IEC 27001/27017/27018, FedRAMP High.

### 4.4 Google Firebase (Authentication & App Services) (`SP-04`)
* **Role & Function:** Client and dealership authentication service (`firebase-admin`, `firebase`) managing dealership user login, tokens, SMS verification, and identity verification.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Appraiso mobile and platform engineering directly administers the Firebase project, auth rules, client tokens, and API connections.
* **Criticality:** **Tier 1 (Mission Critical)**
* **Data Handled:** Restricted PII (dealership user mobile phone numbers, email addresses, session JWT tokens, FCM push tokens).
* **Compliance Posture:** SOC 1/2/3, ISO 27001, GDPR Compliant.

### 4.5 Google Cloud Identity (`SP-05`)
* **Role & Function:** Enterprise directory service and identity governance plane. Manages administrative user identities, multi-factor authentication (MFA / 2-Step Verification), Context-Aware Access policies, and Google Cloud IAM federation.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Appraiso Cloud Security administers the project IAM baseline, service accounts, and role assignments directly.
* **Criticality:** **Tier 1 (Mission Critical)**
* **Data Handled:** Confidential identity directory metadata, administrative usernames, group memberships, MFA security key registrations, and audit authentication logs.
* **Compliance Posture:** SOC 2/3, ISO 27001, ISO 27018, FedRAMP High.

### 4.6 Microsoft Entra ID (Azure AD) (`SP-06`)
* **Role & Function:** MSXI corporate enterprise identity provider. Serves as the Single Sign-On (SSO) authority for all MSXI corporate employees, appraisers, and auditors accessing Appraiso resources. Integrates with GCP via Workload Identity Federation (WIF) and SAML 2.0 enterprise application mappings.
* **Management Boundary:** **MSXI Corporate Managed (Not in Our Hands)** — The Microsoft Entra ID tenant is administered and governed exclusively by MSXI Corporate Enterprise IT. Appraiso configures and manages the GCP side of the trust via Workload Identity Federation (WIF pool `appraiso-msxi-wif`).
* **Criticality:** **Tier 1 (Mission Critical)**
* **Data Handled:** Confidential corporate user principal names (UPNs), active directory metadata, SAML claims, and security group tokens.
* **Compliance Posture:** SOC 1/2/3, ISO/IEC 27001, FedRAMP High, CSA STAR Level 2.

### 4.7 MSX International (MSXI) — Parent Enterprise Integration (`SP-07`)
* **Role & Function:** Parent corporate enterprise and automotive dealer integration network. Provides business workflow portals, OEM dealership interfaces, dealership account management, and vehicle appraisal distribution.
* **Management Boundary:** **MSXI Corporate Managed**
* **Criticality:** **Tier 1 (Mission Critical)**
* **Data Handled:** Restricted PII (dealer personnel names, business emails) and Confidential business data (vehicle valuations, damage appraisal records, OEM inspection matrices).
* **Compliance Posture:** ISO 27001, SOC 2 Type II, TISAX AL3, GDPR.

### 4.8 GitHub Enterprise / Cloud (MSXI Private Org) (`SP-08`)
* **Role & Function:** Source code version control, software supply chain management, and automated CI/CD deployments. Executes automated pull request security testing, Trivy container image scanning, Dependabot software composition analysis, and Terraform deployment pipelines.
* **Management Boundary:** **MSXI Corporate Managed (Private Enterprise Organization)** — Appraiso holds developer & repository maintainer access.
* **Criticality:** **Tier 2 (Operational Dependency)**
* **Data Handled:** Confidential source code, Terraform IaC blueprints, Dockerfiles, and encrypted GitHub repository action secrets.
* **Compliance Posture:** SOC 1/2 Type II, ISO/IEC 27001, FedRAMP Tailored.

### 4.9 Qdrant Vector Database (Qdrant Solutions GmbH) (`SP-09`)
* **Role & Function:** Specialized AI vector database engine distribution (`QDRANT_HOST`, `QDRANT_API_KEY`). Deployed as a containerized service on dedicated Google Compute Engine instances to provide similarity indexing for vehicle damage embeddings.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Private VPC internal IP on port 6333.
* **Criticality:** **Tier 2 (Operational Dependency)**
* **Data Handled:** Internal mathematical vector representations (768/1536-dimensional embeddings) and appraisal correlation UUIDs. Zero plaintext customer PII stored in Qdrant collections.
* **Compliance Posture:** SOC 2 Type II Certified, GDPR Compliant, ISO 27001.

### 4.10 Mailgun Technologies Inc. (Sinch) (`SP-10`)
* **Role & Function:** Transactional email notification engine (`mailgun.js`, `mailgun.util.js`). Delivers automated vehicle appraisal status updates, customer inspection dispatch notifications, and appraisal PDF summary links to automotive dealership managers.
* **Management Boundary:** **Directly Managed (In Our Hands)** — Appraiso engineering provisions and rotates the API key in Google Secret Manager under secret ID `mailgun-api-key` with CMEK encryption.
* **Criticality:** **Tier 3 (Supporting Service)**
* **Data Handled:** Restricted PII (dealership recipient email addresses and mobile contact numbers) and transactional appraisal reference IDs.
* **Compliance Posture:** SOC 2 Type II, ISO 27001, HIPAA Eligible, GDPR Compliant.

### 4.11 Microsoft Graph API (`SP-11`)
* **Role & Function:** Microsoft enterprise API endpoint configured in the client authentication layer (`graph.microsoft.com/v1.0/me`) for retrieving corporate user profile data, display names, and organizational email.
* **Management Boundary:** **MSXI Corporate Managed (Delegated User Scopes)**
* **Criticality:** **Tier 3 (Supporting Service)**
* **Data Handled:** Authenticated MSXI corporate employee profile attributes (display name, email, job title, office location) retrieved dynamically during active user sessions.
* **Compliance Posture:** SOC 1/2/3, ISO 27001, FedRAMP High, HIPAA, GDPR Compliant.

### 4.12 jsDelivr (ProspectOne / CDN) (`SP-12`)
* **Role & Function:** Public open-source content delivery network (CDN) loaded dynamically by the frontend client to fetch client-side utility libraries (`heic2any` for vehicle photo image format conversion, `xlsx` for client-side appraisal Excel exports).
* **Management Boundary:** **External SaaS / Client Browser CDN**
* **Criticality:** **Tier 3 (Supporting Service - Low Risk)**
* **Data Handled:** Public / Open Source JavaScript. Zero customer data or PII transmitted or stored. Subresource Integrity (SRI) hashes enforced.
* **Compliance Posture:** ISO 27001 (Multi-CDN providers: Fastly/Cloudflare/BunnyCDN), GDPR Compliant.

### 4.13 UI Avatars (`SP-13`)
* **Role & Function:** Public avatar generator API (`ui-avatars.com`) loaded in the frontend layout to render initials-based fallback avatars for users when custom profile photos are absent.
* **Management Boundary:** **External SaaS / Client Browser API**
* **Criticality:** **Tier 3 (Supporting Service - Low Risk)**
* **Data Handled:** Public / Non-Sensitive. Only user initials or first name query parameters in HTTP GET URL query (`?name=John+Doe`); stateless image generation, zero PII retained.
* **Compliance Posture:** Stateless HTTPS microservice, GDPR Compliant (no personal tracking or storage).

---

## 5. Service Provider Criticality Classification Framework

Appraiso categorizes all external vendors into three criticality tiers, dictating vetting depth, contractual SLAs, and incident response requirements:

| Criticality Tier | Definition | Appraiso Providers | Review Cadence | Security & SLA Threshold |
| :--- | :--- | :--- | :---: | :--- |
| **Tier 1 (Mission Critical)** | Services whose disruption immediately halts core business operations or exposes sensitive PII/Confidential data. | GCP Console, Vertex AI, Firebase, Cloud Identity, Microsoft Entra ID, MSXI Platform | **Annual (or on change)** | SOC 2 Type II / ISO 27001 mandatory; 99.95%+ uptime SLA; 24/7 security contact; WIF/MFA enforced. |
| **Tier 2 (Operational Dependency)** | Services essential for ongoing software deployment, OCR extraction, database indexing, or operational workflows, but where short-term failover/hold is viable. | Google Document AI, GitHub Enterprise, Qdrant Vector DB | **Annual** | SOC 2 Type II / ISO 27001; Least privilege API keys; Branch protection; Daily snapshot recovery. |
| **Tier 3 (Supporting Service)** | Peripheral communication, profile queries, or client-side utility delivery whose temporary loss does not halt appraisal evaluation. | Mailgun (Sinch), Microsoft Graph API, jsDelivr (CDN), UI Avatars | **Annual** | Standard terms of service / Open CDN; TLS 1.3 encryption in transit; API key storage in Google Secret Manager (`mailgun-api-key`). |

---

## 6. Annual Review Cadence & Event-Triggered Review Triggers

### 6.1 Standard Annual Review Cadence
In compliance with CIS Safeguard 15.1, the complete inventory of service providers MUST be formally reviewed and re-approved by the Appraiso Security Governance Committee **at least once every 12 calendar months**.

### 6.2 Event-Triggered Off-Cycle Reviews
An off-cycle re-evaluation and inventory update MUST occur within **14 business days** upon the occurrence of any of the following triggering events:
1. **Architectural Alteration:** Introduction of a new SaaS platform, cloud provider, or database vendor into the production environment.
2. **Material Contract / Scope Amendment:** Any contract modification expanding the scope of data stored or accessed by an existing provider (e.g., granting a vendor access to customer PII).
3. **Vendor Security Incident or CVE Disclosure:** Public notification of a data breach, compromise of vendor infrastructure, or major supply chain vulnerability.
4. **Merger, Acquisition, or Corporate Restructuring:** Structural ownership transfer of a critical service provider.
5. **Vendor Decommissioning:** Formal retirement and offboarding of a third-party service provider.

---

## 7. Roles and Governance Responsibilities

| Role | Responsibilities under CIS Safeguard 15.1 |
| :--- | :--- |
| **MSXI Data Governance Officer** | Serves as executive sponsor; approves data classification mappings; ensures cross-enterprise alignment with MSXI risk registers. |
| **Head of Cloud Security** | Maintains the authoritative `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv`; collects annual SOC 2/ISO reports; conducts annual vendor reviews; validates WIF and IAM federations. |
| **Lead DevOps & Platform Engineer** | Executes automated repository verification scripts; manages technical connection configurations (GitHub WIF, GCP IAM bindings, Firebase config); executes technical offboarding. |
| **Engineering Custodians** | Designated technical point of contact for individual service providers (e.g., AI team owns Vertex AI/Doc AI/Qdrant, Mobile team owns Firebase). |

---

## 8. Automated Audit Verification & Artifact Trail

To guarantee continuous compliance verification without manual overhead, Appraiso employs an automated compliance test suite:

1. **Automated Baseline Verification:** [`scripts/verify_repo_service_provider_baseline.ps1`](./scripts/verify_repo_service_provider_baseline.ps1) parses the master inventory, verifies mandatory schema fields, validates all 13 verified providers, checks signoff dates, and dynamically generates [`CIS_15_1_AUDITOR_EVIDENCE.csv`](./CIS_15_1_AUDITOR_EVIDENCE.csv).
2. **Executive Documentation Generator:** [`generate_cis15_1_standalone_doc.py`](./generate_cis15_1_standalone_doc.py) produces formatted auditor `.docx` and `.html` compliance reports.

---
*Appraiso Information Security • Governed under MSXI Data Governance & CIS Controls v8.1 Baseline*
