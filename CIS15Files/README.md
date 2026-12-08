# CIS Control 15: Service Provider Management
## Appraiso Security Governance & Safeguard Implementations (CIS 15.1 - 15.7)

This directory houses the compliance assets, formal policies, vendor registers, data classification matrices, auditor reports, and automated verification scripts for **CIS Critical Security Control 15 (Service Provider Management)**.

> **CIS Control 15 Goal:** Develop a process to evaluate service providers who hold sensitive data, or are responsible for an enterprise's critical IT platforms or processes, to ensure these providers are protecting those platforms and data appropriately.

---

## 🏛️ Operational Custody & Management Boundary Framework

Appraiso establishes a strict operational demarcation across all 13 verified third-party dependencies:
* **Directly Managed (In Our Hands):** GCP Console & Core Cloud Infrastructure, Google Cloud Vertex AI, Google Cloud Document AI, Google Firebase, Google Cloud Identity, Qdrant Vector Database, Mailgun (Sinch).
* **MSXI Corporate Managed (Upstream Tenant):** Microsoft Entra ID (Azure AD SSO via WIF), MSX International (Parent Dealership Platform), GitHub Enterprise (Private Enterprise Org), Microsoft Graph API (`/v1.0/me`).
* **External Client SaaS / CDN:** jsDelivr (Open Source CDN with SRI hashes), UI Avatars (`ui-avatars.com`).

---

## Safeguard Roadmap (CIS Controls v8 / v8.1) — 100% COMPLIANT

| Safeguard | Title | IG | Status | Target Folder | Master Guide | Executive Word / HTML Reports |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| **CIS 15.1** | **Establish & Maintain an Inventory of Service Providers** | IG1 | **PASS (8/8)** | [`CIS_15.1/`](./CIS_15.1/) | [🌟 Start Here](./CIS_15.1/START_HERE.md) | [Word Doc](./CIS_15.1/Appraiso_CIS_15.1_Service_Provider_Inventory_and_Management.docx) • [HTML](./CIS_15.1/Appraiso_CIS_15.1_Service_Provider_Inventory_and_Management.html) |
| **CIS 15.2** | **Establish & Maintain a Service Provider Management Policy** | IG2 | **PASS (8/8)** | [`CIS_15.2/`](./CIS_15.2/) | [🌟 Start Here](./CIS_15.2/START_HERE.md) | [Word Doc](./CIS_15.2/Appraiso_CIS_15.2_Service_Provider_Management_Policy.docx) • [HTML](./CIS_15.2/Appraiso_CIS_15.2_Service_Provider_Management_Policy.html) |
| **CIS 15.3** | **Classify Service Providers** | IG2 | **PASS (7/7)** | [`CIS_15.3/`](./CIS_15.3/) | [🌟 Start Here](./CIS_15.3/START_HERE.md) | [Word Doc](./CIS_15.3/Appraiso_CIS_15.3_Service_Provider_Classification.docx) • [HTML](./CIS_15.3/Appraiso_CIS_15.3_Service_Provider_Classification.html) |
| **CIS 15.4** | **Ensure Contracts Include Security Requirements** | IG2 | **PASS (8/8)** | [`CIS_15.4/`](./CIS_15.4/) | [🌟 Start Here](./CIS_15.4/START_HERE.md) | [Word Doc](./CIS_15.4/Appraiso_CIS_15.4_Contract_Security_Requirements.docx) • [HTML](./CIS_15.4/Appraiso_CIS_15.4_Contract_Security_Requirements.html) |
| **CIS 15.5** | **Assess Service Providers** | IG2 | **PASS (7/7)** | [`CIS_15.5/`](./CIS_15.5/) | [🌟 Start Here](./CIS_15.5/START_HERE.md) | [Word Doc](./CIS_15.5/Appraiso_CIS_15.5_Service_Provider_Assessments.docx) • [HTML](./CIS_15.5/Appraiso_CIS_15.5_Service_Provider_Assessments.html) |
| **CIS 15.6** | **Monitor Service Providers** | IG3 | **PASS (6/6)** | [`CIS_15.6/`](./CIS_15.6/) | [🌟 Start Here](./CIS_15.6/START_HERE.md) | [Word Doc](./CIS_15.6/Appraiso_CIS_15.6_Service_Provider_Monitoring.docx) • [HTML](./CIS_15.6/Appraiso_CIS_15.6_Service_Provider_Monitoring.html) |
| **CIS 15.7** | **Securely Decommission Service Providers** | IG3 | **PASS (7/7)** | [`CIS_15.7/`](./CIS_15.7/) | [🌟 Start Here](./CIS_15.7/START_HERE.md) | [Word Doc](./CIS_15.7/Appraiso_CIS_15.7_Service_Provider_Decommissioning.docx) • [HTML](./CIS_15.7/Appraiso_CIS_15.7_Service_Provider_Decommissioning.html) |

---

## 📦 Consolidated Auditor Submission Package

* 👉 **[`AUDITOR_PACKAGE/`](./AUDITOR_PACKAGE/)** — [📘 Executive Submission Guide (README_FOR_AUDITOR.md)](./AUDITOR_PACKAGE/README_FOR_AUDITOR.md)
  * Houses all **41 bundled audit deliverables** (all 7 executive Word docs, printable HTML reports, raw evidence matrices, signed annual reviews, and policies).
  * Build Script: [`AUDITOR_PACKAGE/build_auditor_package.ps1`](./AUDITOR_PACKAGE/build_auditor_package.ps1)

---

## 🛠️ Master Verification Commands

### 1. Run Complete Control 15 Verification Suite (51 Controls Evaluated)
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\verify_all_cis_15_safeguards.ps1"
```

### 2. Rebuild Auditor Submission Package
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\AUDITOR_PACKAGE\build_auditor_package.ps1"
```
