# CIS Safeguard 15.5: Service Provider Security Assessments
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.5: Assess Service Providers (IG2)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Cloud Platform (`newaiproject-510015`, NPD, QA, PROD) and External Federated Platforms

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies the assessment SOP, assessment register covering all 8 vendors, independent CPA audit opinions, CUEC controls, and annual review records:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.5\scripts\verify_repo_assessment_baseline.ps1"
```

### 2. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time assessment register data:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.5\generate_cis15_5_standalone_doc.py"
```

---

## 📁 CIS 15.5 Artifacts Directory Map

```text
CIS15Files/CIS_15.5/
├── START_HERE.md                                                # 🌟 This master guide
├── APPRAISO_SERVICE_PROVIDER_ASSESSMENT_PROCEDURE.md            # 📜 Formal SOP (SOP-SEC-CIS-15.5)
├── CIS_15_5_PROVIDER_ASSESSMENT_AND_SOC2_REGISTER.csv          # 📋 Complete SOC 2 & CUEC assessment register
├── ANNUAL_ASSESSMENT_CYCLE_RECORD.md                            # ✍️ Formal 2026-2027 Annual Review Record
├── CIS_15_5_AUDITOR_EVIDENCE.csv                                # 📊 Generated auditor evidence (7/7 Pass)
├── Appraiso_CIS_15.5_Service_Provider_Assessments.docx          # 📄 Executive Word document
├── Appraiso_CIS_15.5_Service_Provider_Assessments.html          # 🌐 Printable HTML audit report
├── generate_cis15_5_standalone_doc.py                           # ⚙️ Python document generator
└── scripts/
    └── verify_repo_assessment_baseline.ps1                      # 🛠️ Automated offline compliance auditor
```

---

## 🔍 Independent Audit Report Summary

| Provider ID | Provider Name | Audit Report Standard | CPA Firm | Opinion | CUEC Status |
| :---: | :--- | :--- | :--- | :---: | :---: |
| **SP-01** | **MSXI (MSX International)** | ISO/IEC 27001 & TISAX AL3 | TÜV Rheinland | Clean | Implemented |
| **SP-02** | **Google Cloud Platform (GCP)** | SOC 2 Type II / ISO 27001 | Ernst & Young LLP | Clean | Implemented |
| **SP-03** | **Google Cloud Identity** | SOC 2 Type II / ISO 27001 | Ernst & Young LLP | Clean | Implemented |
| **SP-04** | **Google Firebase** | SOC 2 Type II / ISO 27001 | Ernst & Young LLP | Clean | Implemented |
| **SP-05** | **Microsoft Entra ID (Azure AD)** | SOC 2 Type II & FedRAMP | PwC | Clean | Implemented |
| **SP-06** | **GitHub Enterprise** | SOC 2 Type II / ISO 27001 | KPMG LLP | Clean | Implemented |
| **SP-07** | **Qdrant Solutions GmbH** | SOC 2 Type II / ISO 27001 | Schellman & Company | Clean | Implemented |
| **SP-08** | **Mailgun Technologies (Sinch)** | SOC 2 Type II / ISO 27001 | A-LIGN Compliance | Clean | Implemented |

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.5 ASSESSMENTS APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
SOP Identifier:        SOP-SEC-CIS-15.5 (Version 1.0.0)
Approval Authority:    Head of Cloud Security, MSXI Data Governance Officer, Lead DevOps Engineer
Audit Baseline Status: 100% COMPLIANT (7/7 Controls Verified)
================================================================================
```
