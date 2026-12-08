# CIS Safeguard 15.2: Service Provider Management Policy
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.2: Establish and Maintain a Service Provider Management Policy (IG2)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Cloud Platform (`newaiproject-510015`, NPD, QA, PROD) and External Federated Services

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies the master policy file, all five lifecycle pillars, lifecycle mapping CSV, and annual sign-off records, regenerating the auditor proof CSV, Word document, and HTML report:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.2\scripts\verify_repo_policy_baseline.ps1"
```

### 2. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time policy and lifecycle mapping data:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.2\generate_cis15_2_standalone_doc.py"
```

---

## 📁 CIS 15.2 Artifacts Directory Map

```text
CIS15Files/CIS_15.2/
├── START_HERE.md                                         # 🌟 This master guide
├── APPRAISO_SERVICE_PROVIDER_MANAGEMENT_POLICY_MASTER.md # 📜 Master Policy (POL-SEC-CIS-15.2)
├── CIS_15_2_POLICY_LIFECYCLE_MAPPING.csv                # 📋 5 Mandatory Lifecycle Pillars to Operational Artifacts
├── ANNUAL_POLICY_REVIEW_RECORD.md                        # ✍️ Formal 2026-2027 Annual Review Record
├── CIS_15_2_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor evidence (8/8 Pass)
├── Appraiso_CIS_15.2_Service_Provider_Management_Policy.docx # 📄 Executive Word document
├── Appraiso_CIS_15.2_Service_Provider_Management_Policy.html # 🌐 Printable HTML audit report
├── generate_cis15_2_standalone_doc.py                    # ⚙️ Python document generator
└── scripts/
    └── verify_repo_policy_baseline.ps1                   # 🛠️ Automated offline compliance auditor
```

---

## 🔍 The Five Mandatory Pillars Required by CIS 15.2

CIS Safeguard 15.2 explicitly requires the policy to address **five distinct phases**:

1. **Inventory:** Mandates continuous tracking of all providers in `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv`.
2. **Classification:** Establishes risk scoring and 3-tier criticality model codified in CIS 15.3.
3. **Vetting:** Mandates SOC 2 Type II, ISO 27001, and CUEC analysis codified in CIS 15.5.
4. **Security Requirements in Contracts:** Enforces 24-hr breach notification, encryption at rest/transit, and right-to-audit codified in CIS 15.4.
5. **Secure Decommissioning:** Details logical access revocation, API key destruction, and data sanitization codified in CIS 15.7.

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.2 MASTER POLICY APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
Policy Identifier:     POL-SEC-CIS-15.2 (Version 2.0.0)
Approval Authority:    Head of Cloud Security, MSXI Data Governance Officer, Lead DevOps Engineer
Audit Baseline Status: 100% COMPLIANT (8/8 Controls Verified)
================================================================================
```
