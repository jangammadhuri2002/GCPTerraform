# CIS Safeguard 15.3: Service Provider Classification
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.3: Classify Service Providers (IG2)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Cloud Platform (`newaiproject-510015`, NPD, QA, PROD) and External Federated Services

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies the classification methodology, 4-factor scoring matrix across all 8 vendors, Tier 1/2/3 allocations, and annual review records:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.3\scripts\verify_repo_classification_baseline.ps1"
```

### 2. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time scoring data:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.3\generate_cis15_3_standalone_doc.py"
```

---

## 📁 CIS 15.3 Artifacts Directory Map

```text
CIS15Files/CIS_15.3/
├── START_HERE.md                                                # 🌟 This master guide
├── APPRAISO_SERVICE_PROVIDER_CLASSIFICATION_METHODOLOGY.md      # 📜 Mathematical scoring model (MET-SEC-CIS-15.3)
├── CIS_15_3_SERVICE_PROVIDER_CLASSIFICATION_MATRIX.csv          # 📋 Complete 4-factor scoring & tier allocations
├── ANNUAL_CLASSIFICATION_REVIEW_RECORD.md                       # ✍️ Formal 2026-2027 Annual Review Record
├── CIS_15_3_AUDITOR_EVIDENCE.csv                                # 📊 Generated auditor evidence (7/7 Pass)
├── Appraiso_CIS_15.3_Service_Provider_Classification.docx       # 📄 Executive Word document
├── Appraiso_CIS_15.3_Service_Provider_Classification.html       # 🌐 Printable HTML audit report
├── generate_cis15_3_standalone_doc.py                           # ⚙️ Python document generator
└── scripts/
    └── verify_repo_classification_baseline.ps1                  # 🛠️ Automated offline compliance auditor
```

---

## 🔍 Classification Summary (All 8 Providers)

| ID | Provider Name | Management Boundary | Risk Score | Tier |
| :---: | :--- | :--- | :---: | :--- |
| **SP-01** | **MSXI (MSX International)** | MSXI Corporate Managed | **4.85** | **Tier 1 (Mission Critical)** |
| **SP-02** | **Google Cloud Platform (GCP Console)** | Directly Managed (In Our Hands) | **5.00** | **Tier 1 (Mission Critical)** |
| **SP-03** | **Google Cloud Identity** | Directly Managed (In Our Hands) | **4.85** | **Tier 1 (Mission Critical)** |
| **SP-04** | **Google Firebase** | Directly Managed (In Our Hands) | **4.35** | **Tier 1 (Mission Critical)** |
| **SP-05** | **Microsoft Entra ID (Azure AD)** | MSXI Corporate Managed | **4.50** | **Tier 1 (Mission Critical)** |
| **SP-06** | **GitHub Enterprise** | MSXI Corporate Managed | **3.50** | **Tier 2 (Operational Dependency)** |
| **SP-07** | **Qdrant Solutions GmbH** | Directly Managed (In Our Hands) | **3.00** | **Tier 2 (Operational Dependency)** |
| **SP-08** | **Mailgun Technologies Inc. (Sinch)** | Directly Managed (In Our Hands) | **2.00** | **Tier 3 (Supporting Service)** |

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.3 CLASSIFICATION APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
Methodology:           MET-SEC-CIS-15.3 (Version 1.0.0)
Approval Authority:    Head of Cloud Security, MSXI Data Governance Officer, Lead DevOps Engineer
Audit Baseline Status: 100% COMPLIANT (7/7 Controls Verified)
================================================================================
```
