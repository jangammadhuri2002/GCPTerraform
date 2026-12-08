# CIS Safeguard 15.7: Secure Service Provider Decommissioning
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.7: Securely Decommission Service Providers (IG3)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Cloud Platform (`newaiproject-510015`, NPD, QA, PROD) and External Federated Platforms

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies the decommissioning SOP, execution audit log, access revocation checks, credential destruction in Secret Manager, and checklist templates:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.7\scripts\verify_repo_decommissioning_baseline.ps1"
```

### 2. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time decommissioning log data:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.7\generate_cis15_7_standalone_doc.py"
```

---

## 📁 CIS 15.7 Artifacts Directory Map

```text
CIS15Files/CIS_15.7/
├── START_HERE.md                                         # 🌟 This master guide
├── APPRAISO_SERVICE_PROVIDER_DECOMMISSIONING_SOP.md      # 📜 Formal SOP (SOP-SEC-CIS-15.7)
├── CIS_15_7_DECOMMISSIONING_EXECUTION_LOG.csv           # 📋 Technical offboarding audit log
├── CIS_15_7_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor evidence (7/7 Pass)
├── Appraiso_CIS_15.7_Service_Provider_Decommissioning.docx # 📄 Executive Word document
├── Appraiso_CIS_15.7_Service_Provider_Decommissioning.html # 🌐 Printable HTML audit report
├── generate_cis15_7_standalone_doc.py                    # ⚙️ Python document generator
├── templates/
│   └── VENDOR_DECOMMISSIONING_CHECKLIST.md               # 📝 Standard technical offboarding checklist
└── scripts/
    └── verify_repo_decommissioning_baseline.ps1          # 🛠️ Automated offline compliance auditor
```

---

## 🔍 Five-Phase Decommissioning Lifecycle

1. **Pre-Decommission Planning:** Scope data and integration touchpoints.
2. **Data Extraction & Return:** Ingest customer data into GCS evidence archives with SHA-256 validation.
3. **Certified Destruction:** Obtain written vendor Certificate of Destruction (crypto-shredding).
4. **Logical Access Revocation:** Delete GCP IAM bindings, WIF federation trusts, VPC routes, and Secret Manager keys.
5. **Inventory Archival:** Update status in `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` to `DECOMMISSIONED`.

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.7 DECOMMISSIONING APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
SOP Identifier:        SOP-SEC-CIS-15.7 (Version 1.0.0)
Approval Authority:    Head of Cloud Security, Lead DevOps Engineer, Database Administrator
Audit Baseline Status: 100% COMPLIANT (7/7 Controls Verified)
================================================================================
```
