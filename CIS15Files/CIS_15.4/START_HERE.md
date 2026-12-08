# CIS Safeguard 15.4: Service Provider Contract Security Requirements
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.4: Ensure Service Provider Contracts Include Security Requirements (IG2)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Commercial Contracts & External Federated Vendor Agreements

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies contractual security policies, contract clause matrix across all 8 vendors, incident SLAs, encryption requirements, and annual review records:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.4\scripts\verify_repo_contract_baseline.ps1"
```

### 2. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time contract matrix data:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.4\generate_cis15_4_standalone_doc.py"
```

---

## 📁 CIS 15.4 Artifacts Directory Map

```text
CIS15Files/CIS_15.4/
├── START_HERE.md                                         # 🌟 This master guide
├── APPRAISO_SECURITY_CONTRACT_REQUIREMENTS_POLICY.md     # 📜 Formal Policy (POL-SEC-CIS-15.4)
├── CIS_15_4_CONTRACT_SECURITY_CLAUSES_MATRIX.csv         # 📋 Vendor-by-vendor contract clause matrix (8/8 compliant)
├── ANNUAL_CONTRACT_REVIEW_RECORD.md                      # ✍️ Formal 2026-2027 Annual Review Record
├── CIS_15_4_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor evidence (8/8 Pass)
├── Appraiso_CIS_15.4_Contract_Security_Requirements.docx # 📄 Executive Word document
├── Appraiso_CIS_15.4_Contract_Security_Requirements.html # 🌐 Printable HTML audit report
├── generate_cis15_4_standalone_doc.py                    # ⚙️ Python document generator
├── templates/
│   └── SECURITY_ADDENDUM_DPA_TEMPLATE.md                 # 📝 Standard DPA schedule template
└── scripts/
    └── verify_repo_contract_baseline.ps1                 # 🛠️ Automated offline compliance auditor
```

---

## 🔍 Contractual Security Clauses Summary

Every provider agreement satisfies the 6 mandatory CIS 15.4 contract clauses:
1. **Minimum Security Program:** ISO 27001 or SOC 2 Type II baseline.
2. **Incident Notification:** Notification within 24 hours of suspected or confirmed compromise.
3. **Encryption Obligation:** AES-256 at rest, TLS 1.3 in transit.
4. **Regulatory Terms:** GDPR Art. 28, CCPA, TISAX AL3.
5. **Right to Audit:** Access to annual third-party independent audit reports.
6. **Data Return & Deletion:** 30-day post-termination certified crypto-shredding.

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.4 CONTRACT SECURITY APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
Policy Identifier:     POL-SEC-CIS-15.4 (Version 1.0.0)
Approval Authority:    Head of Cloud Security, MSXI Data Governance Officer, Lead DevOps Engineer
Audit Baseline Status: 100% COMPLIANT (8/8 Controls Verified)
================================================================================
```
