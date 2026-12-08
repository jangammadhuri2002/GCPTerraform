# CIS 8.4 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Time Synchronization, Dual NTP Sources & Universal UTC

📄 **[📥 Official Auditor Submission Word Document (.docx)](./Appraiso_CIS_8.4_Standardize_Time_Synchronization.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report](./Appraiso_CIS_8.4_Standardize_Time_Synchronization.html)** *(Press Ctrl+P to save as PDF)*  
🚀 **[Field Manual: What to Do When You Get Live Access](./HOW_TO_START_ONCE_YOU_GET_ACCESS.md)**  
📘 **[Full Architecture Specification & Policy](./TIME_SYNCHRONIZATION_ARCHITECTURE_AND_POLICY.md)**  
📊 **[Component Time Sources Matrix](./TIME_SOURCES_MATRIX.csv)**  
💻 **[Developer UTC Coding Standards](./code_templates/appraiso_utc_logging_standards.md)**  

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.4 (Standardize Time Synchronization - IG2)**, an auditor wants proof of three simple things:
1. **Are all clocks synchronized?** So logs from web servers, databases, and IAM match to the millisecond during incident investigations.
2. **Do you have at least TWO time sources?** Redundancy so time sync never fails if one server goes down.
3. **Is UTC enforced universally?** All timestamps in UTC (`ISO 8601`) to eliminate daylight savings and timezone confusion.

---

## 2. How Appraiso Solves This (The Dual-Source Answer)

* **Primary Time Source:** Google Cloud Internal Hypervisor NTP (`metadata.google.internal` / `169.254.169.254`). Local-link, zero internet latency.
* **Secondary Time Source:** Google Public Stratum 1 Anycast Cluster (`time1.google.com` to `time4.google.com`).
* **Universal Timezone:** 100% of Cloud SQL records (`GETUTCDATE()`), Cloud Run API logs, and storage metadata are stamped in **UTC**.

---

## 3. Master Cheat Sheet: What is Input? What is Output? Which Tool Does What?

| What We Are Doing | What is the INPUT? (Source) | Which SCRIPT / DOC handles it? | What is the OUTPUT? (Auditor Deliverable) |
| :--- | :--- | :--- | :--- |
| **Step-by-Step Live Access Manual** | Live GCP access next week | 🚀 [`HOW_TO_START_ONCE_YOU_GET_ACCESS.md`](./HOW_TO_START_ONCE_YOU_GET_ACCESS.md) | Ready-to-execute SOP for your engineers |
| **Audit Time Sync & Clock Drift (1-Click)** | Target Scope (e.g. `newaiproject-510015`) | ⚡ [`scripts/audit_time_synchronization.ps1`](./scripts/audit_time_synchronization.ps1) | • `CIS_8.4_TIME_SYNC_EVIDENCE.csv`<br>• `CIS_8.4_TIME_SYNC_AUDIT_REPORT.md` |
| **Apply Chrony & UTC to GCE VMs via gcloud** | Target VM & Zone | 🛠️ [`scripts/apply_vm_time_sync_gcloud.ps1`](./scripts/apply_vm_time_sync_gcloud.ps1) | Automatically pushes configuration remotely |
| **Harden Linux VMs (Direct on VM)** | Linux Host / VM | 🐧 [`scripts/configure_linux_ntp_chrony.sh`](./scripts/configure_linux_ntp_chrony.sh) | Sets up Chrony with dual sources and enforces UTC |
| **Validate Database Timezone** | Cloud SQL Instance | 🗄️ [`scripts/validate_cloud_sql_timezone.sql`](./scripts/validate_cloud_sql_timezone.sql) | Proves database tables use UTC defaults |
| **Developer Code Standard** | Application Code (Python/Node/C#) | 💻 [`code_templates/appraiso_utc_logging_standards.md`](./code_templates/appraiso_utc_logging_standards.md) | Enforces ISO 8601 `Z` format across microservices |
| **Full Technical Specification** | Dual-source architecture | 📋 [`TIME_SYNCHRONIZATION_ARCHITECTURE_AND_POLICY.md`](./TIME_SYNCHRONIZATION_ARCHITECTURE_AND_POLICY.md) | Official compliance policy for auditor review |
| **Component Matrix** | 9 Appraiso components | 📊 [`TIME_SOURCES_MATRIX.csv`](./TIME_SOURCES_MATRIX.csv) | Full inventory of time sources and drift tolerances |

---

## 4. How to Run the Time Sync Verifier Script (1-Click)

Run this safe, read-only PowerShell command:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.4\scripts\audit_time_synchronization.ps1"
```

* **What it does:** Verifies reachability of Google's public and internal time servers, calculates live clock drift offset in milliseconds, and exports the CSV and Markdown reports for your auditor!
