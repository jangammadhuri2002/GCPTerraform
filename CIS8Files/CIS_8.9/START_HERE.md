# CIS 8.9 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Centralize Audit Logs Across Enterprise Assets (IG2)

📄 **[📥 Official Auditor Submission Word Document (.docx)](./Appraiso_CIS_8.9_Centralize_Audit_Logs.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report](./Appraiso_CIS_8.9_Centralize_Audit_Logs.html)** *(Press Ctrl+P to save as PDF)*  
📘 **[Full Architecture Specification & Policy](./CENTRALIZED_LOGGING_ARCHITECTURE_AND_POLICY.md)**  
📊 **[The 13 Log Filters & SIEM Mapping Register](./LOG_FILTER_SPECIFICATION_AND_SIEM_MAPPING.csv)**  
🏗️ **[Terraform Cross-Project Central Sinks Blueprint](./terraform/main.tf)**  

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.9 (Centralize Audit Logs - IG2)**, an auditor wants proof that:
1. **Logs are NOT trapped in silos:** All logs from DEV, UAT, and PROD flow into **one central destination** (SIEM or a Central Cloud Security Repository).
2. **You filter out noise:** You do NOT dump meaningless debug logs that cost thousands of dollars; you filter for **13 high-fidelity security events**.
3. **Logs are tamper-proof:** Workload developers in PROD cannot delete the central security logs.

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Tool Does What?

| What We Are Doing | What is the INPUT? (Source) | Which SCRIPT / DOC handles it? | What is the OUTPUT? (Auditor Deliverable) |
| :--- | :--- | :--- | :--- |
| **Verify Centralized Log Sinks (1-Click)** | Target Scope (e.g. `newaiproject-510015`) | ⚡ [`scripts/verify_centralized_logging.ps1`](./scripts/verify_centralized_logging.ps1) | • `CIS_8.9_CENTRALIZED_LOGGING_EVIDENCE.csv`<br>• `CIS_8.9_CENTRALIZED_LOGGING_AUDIT_REPORT.md` |
| **Deploy Cross-Project Central Sinks** | DEV, UAT, PROD Projects | 🏗️ [`terraform/main.tf`](./terraform/main.tf) | Provisions GCP Log Sinks with the 13 filters |
| **High-Fidelity Log Filter Matrix** | 13 Security Domains | 📊 [`LOG_FILTER_SPECIFICATION_AND_SIEM_MAPPING.csv`](./LOG_FILTER_SPECIFICATION_AND_SIEM_MAPPING.csv) | Full mapping of GCP filter syntax to LevelBlue events |
| **Full Technical Architecture Policy** | Multi-Project Architecture | 📋 [`CENTRALIZED_LOGGING_ARCHITECTURE_AND_POLICY.md`](./CENTRALIZED_LOGGING_ARCHITECTURE_AND_POLICY.md) | Official compliance policy for auditor review |

---

## 3. How to Run the 1-Click Verification Script

Run this safe, read-only PowerShell command:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.9\scripts\verify_centralized_logging.ps1"
```

* **What it does:** Discovers all active Log Router sinks in your project, verifies their central destinations (Pub/Sub, BigQuery, or GCS), checks operational state, and exports the CSV and Markdown audit report!
