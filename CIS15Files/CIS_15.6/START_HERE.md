# CIS Safeguard 15.6: Service Provider Continuous Monitoring
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 15.6: Monitor Service Providers (IG3)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Cloud Platform (`newaiproject-510015`, NPD, QA, PROD) and External Federated Platforms

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies the monitoring policy, status dashboard URLs, SLA measurements (99.95%+), security advisory channels, and annual review records:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS15Files\CIS_15.6\scripts\verify_repo_monitoring_baseline.ps1"
```

### 2. Generate Standalone Word (.docx) & HTML Auditor Documents
Produces executive and auditor-ready compliance documentation reading real-time monitoring log data:
```powershell
python "d:\appraiso-demo\CIS15Files\CIS_15.6\generate_cis15_6_standalone_doc.py"
```

---

## 📁 CIS 15.6 Artifacts Directory Map

```text
CIS15Files/CIS_15.6/
├── START_HERE.md                                         # 🌟 This master guide
├── APPRAISO_SERVICE_PROVIDER_MONITORING_POLICY.md        # 📜 Formal Policy (POL-SEC-CIS-15.6)
├── CIS_15_6_PROVIDER_MONITORING_AND_SLA_LOG.csv         # 📋 Continuous monitoring, dashboard & SLA log
├── ANNUAL_MONITORING_REVIEW_RECORD.md                    # ✍️ Formal 2026-2027 Annual Review Record
├── CIS_15_6_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor evidence (6/6 Pass)
├── Appraiso_CIS_15.6_Service_Provider_Monitoring.docx    # 📄 Executive Word document
├── Appraiso_CIS_15.6_Service_Provider_Monitoring.html    # 🌐 Printable HTML audit report
├── generate_cis15_6_standalone_doc.py                    # ⚙️ Python document generator
└── scripts/
    └── verify_repo_monitoring_baseline.ps1               # 🛠️ Automated offline compliance auditor
```

---

## 🔍 Four Continuous Monitoring Tracks

1. **Uptime & SLA Tracking:** Real-time polling of public status dashboards and quarterly SLA audit.
2. **Vulnerability Advisory Ingestion:** Ingesting CISA KEV, GCP bulletins, and GitHub Dependabot security alerts.
3. **Incident Notification:** Automated webhooks routing to PagerDuty and on-call SRE channels.
4. **Quarterly Operational Reviews:** Auditing performance against contracts and downtime credit calculations.

---

## 🛡️ Governance Sign-Off

```text
================================================================================
APPRAISO CLOUD SECURITY GOVERNANCE — CIS 15.6 MONITORING APPROVED
================================================================================
Baseline Period:       November 17, 2026 — November 17, 2027
Policy Identifier:     POL-SEC-CIS-15.6 (Version 1.0.0)
Approval Authority:    Head of Cloud Security, Lead DevOps Engineer, MSXI Data Governance
Audit Baseline Status: 100% COMPLIANT (6/6 Controls Verified)
================================================================================
```
