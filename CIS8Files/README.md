# CIS Control 8: Audit Log Management
## Appraiso Security Governance & Safeguard Implementations

This directory houses the compliance assets, automated audit scripts, formal policy standards, and auditor-ready registers for **CIS Control 8 (Audit Log Management)**.

📄 **[📥 Download / View Official Word Document (.docx)](./Appraiso_CIS_8_Audit_Log_Management_Process_and_Evidence.docx)**

---

## Safeguard Folders (Implementation Group 1 - Foundational)

| Safeguard | Title | Implementation Status | Path | Master Guide |
| :--- | :--- | :--- | :--- | :--- |
| **CIS 8.1** | **Establish & Maintain an Audit Log Management Process** | **Active & Verified (100%)** | [`CIS_8.1/`](./CIS_8.1/) | [CIS 8.1 Guide](./CIS_8.1/START_HERE.md) |
| **CIS 8.2** | **Collect Audit Logs** | **Active & Verified (100%)** | [`CIS_8.2/`](./CIS_8.2/) | [CIS 8.2 Guide](./CIS_8.2/START_HERE.md) |
| **CIS 8.3** | **Ensure Adequate Audit Log Storage** | **Active & Verified (100%)** | [`CIS_8.3/`](./CIS_8.3/) | [CIS 8.3 Guide](./CIS_8.3/START_HERE.md) |
| **CIS 8.4** | **Standardize Time Synchronization** | **Active & Verified (100%)** | [`CIS_8.4/`](./CIS_8.4/) | [CIS 8.4 Guide](./CIS_8.4/START_HERE.md) |
| **CIS 8.5** | **Collect Detailed Audit Logs** | **Active & Verified (100%)** | [`CIS_8.5/`](./CIS_8.5/) | [CIS 8.5 Guide](./CIS_8.5/START_HERE.md) |
| **CIS 8.6** | **Collect DNS Query Audit Logs** | **Active & Verified (100%)** | [`CIS_8.6/`](./CIS_8.6/) | [CIS 8.6 Guide](./CIS_8.6/START_HERE.md) |
| **CIS 8.7** | **Collect URL Request Audit Logs** | **Active & Verified (100%)** | [`CIS_8.7/`](./CIS_8.7/) | [CIS 8.7 Guide](./CIS_8.7/START_HERE.md) |
| **CIS 8.8** | **Collect Command-Line Audit Logs** | **Active & Verified (100%)** | [`CIS_8.8/`](./CIS_8.8/) | [CIS 8.8 Guide](./CIS_8.8/START_HERE.md) |
| **CIS 8.9** | **Centralize Audit Logs** | **Active & Verified (100%)** | [`CIS_8.9/`](./CIS_8.9/) | [CIS 8.9 Guide](./CIS_8.9/START_HERE.md) |
| **CIS 8.10** | **Retain Audit Logs** | **Active & Verified (100%)** | [`CIS_8.10/`](./CIS_8.10/) | [CIS 8.10 Guide](./CIS_8.10/START_HERE.md) |
| **CIS 8.11** | **Conduct Audit Log Reviews** | **Planned / On Wish List (Automation Blueprint Ready)** | [`CIS_8.11/`](./CIS_8.11/) | [CIS 8.11 Plan](./CIS_8.11/IMPLEMENTATION_PLAN_AND_WISHLIST.md) |
| **CIS 8.12** | **Collect Service Provider Logs** | **Active & Verified (Pending MSXI Clarity)** | [`CIS_8.12/`](./CIS_8.12/) | [CIS 8.12 Guide](./CIS_8.12/START_HERE.md) |

---

## Active Safeguard Folders & Cheat Sheets

All policy documents, requirements matrices, technical specifications, and automated audit scripts are organized in their respective safeguard folders:

👉 **[`CIS8Files/CIS_8.1/`](./CIS_8.1/)** — [🌟 Start Here (CIS 8.1 Master Cheat Sheet)](./CIS_8.1/START_HERE.md)  
* 📄 **[Download CIS 8.1 Word Doc (`Appraiso_CIS_8.1_Audit_Log_Management_Process.docx`)](./CIS_8.1/Appraiso_CIS_8.1_Audit_Log_Management_Process.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.1_Audit_Log_Management_Process.html`)](./CIS_8.1/Appraiso_CIS_8.1_Audit_Log_Management_Process.html)**  
* [Formal Enterprise Policy & SOP (`APPRAISO_AUDIT_LOG_MANAGEMENT_POLICY.md`)](./CIS_8.1/APPRAISO_AUDIT_LOG_MANAGEMENT_POLICY.md)  
* [Granular Logging Requirements Matrix (`LOGGING_REQUIREMENTS_MATRIX.csv`)](./CIS_8.1/LOGGING_REQUIREMENTS_MATRIX.csv)  
* [GCP Admin Activity Logs & Access Level Guide (`GCP_ADMIN_ACTIVITY_LOGS_AND_ACCESS_GUIDE.md`)](./CIS_8.1/GCP_ADMIN_ACTIVITY_LOGS_AND_ACCESS_GUIDE.md)  
* [Annual Review & Sign-Off Record (`ANNUAL_REVIEW_RECORD.md`)](./CIS_8.1/ANNUAL_REVIEW_RECORD.md)  

👉 **[`CIS8Files/CIS_8.2/`](./CIS_8.2/)** — [🌟 Start Here (CIS 8.2 Master Cheat Sheet)](./CIS_8.2/START_HERE.md)  
* 💬 **[What to Ask MSXI Team & Step-by-Step Field Manual (`WHAT_TO_ASK_MSXI_TEAM_STEP_BY_STEP.md`)](./CIS_8.2/WHAT_TO_ASK_MSXI_TEAM_STEP_BY_STEP.md)**  
* 📄 **[Download CIS 8.2 Word Doc (`Appraiso_CIS_8.2_LevelBlue_SIEM_Integration_Prerequisites.docx`)](./CIS_8.2/Appraiso_CIS_8.2_LevelBlue_SIEM_Integration_Prerequisites.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.2_LevelBlue_SIEM_Integration_Prerequisites.html`)](./CIS_8.2/Appraiso_CIS_8.2_LevelBlue_SIEM_Integration_Prerequisites.html)**  
* [MSXI LevelBlue Integration Guide (`MSXI_LEVELBLUE_INTEGRATION_GUIDE.md`)](./CIS_8.2/MSXI_LEVELBLUE_INTEGRATION_GUIDE.md)  
* [Data Access Audit Log Specification (`DATA_ACCESS_AUDIT_LOG_SPECIFICATION.md`)](./CIS_8.2/DATA_ACCESS_AUDIT_LOG_SPECIFICATION.md)  
* 🏗️ [Terraform Deployment Blueprint (`terraform/main.tf`)](./CIS_8.2/terraform/main.tf)  
* ⚡ [1-Click Data Access Activator (`enable_data_access_logs.ps1`)](./CIS_8.2/scripts/enable_data_access_logs.ps1)  
* 🔍 [LevelBlue Readiness Verifier (`verify_levelblue_readiness.ps1`)](./CIS_8.2/scripts/verify_levelblue_readiness.ps1)  

👉 **[`CIS8Files/CIS_8.3/`](./CIS_8.3/)** — [🌟 Start Here (CIS 8.3 Master Cheat Sheet)](./CIS_8.3/START_HERE.md)  
* [Storage Capacity & Retention Specification (`STORAGE_CAPACITY_AND_RETENTION_SPECIFICATION.md`)](./CIS_8.3/STORAGE_CAPACITY_AND_RETENTION_SPECIFICATION.md)  
* [Storage & Immutability Audit Script (`audit_log_storage_and_retention.ps1`)](./CIS_8.3/scripts/audit_log_storage_and_retention.ps1)  

👉 **[`CIS8Files/CIS_8.4/`](./CIS_8.4/)** — [🌟 Start Here (CIS 8.4 Master Cheat Sheet)](./CIS_8.4/START_HERE.md)  
* 🚀 **[What to Do When You Get Live Access (Field Manual)](./CIS_8.4/HOW_TO_START_ONCE_YOU_GET_ACCESS.md)**  
* 📄 **[Download CIS 8.4 Word Doc (`Appraiso_CIS_8.4_Standardize_Time_Synchronization.docx`)](./CIS_8.4/Appraiso_CIS_8.4_Standardize_Time_Synchronization.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.4_Standardize_Time_Synchronization.html`)](./CIS_8.4/Appraiso_CIS_8.4_Standardize_Time_Synchronization.html)**  
* [Time Synchronization Architecture & Policy (`TIME_SYNCHRONIZATION_ARCHITECTURE_AND_POLICY.md`)](./CIS_8.4/TIME_SYNCHRONIZATION_ARCHITECTURE_AND_POLICY.md)  
* [Granular Time Sources Matrix (`TIME_SOURCES_MATRIX.csv`)](./CIS_8.4/TIME_SOURCES_MATRIX.csv)  
* 💻 [Developer UTC Coding Standards Template (`appraiso_utc_logging_standards.md`)](./CIS_8.4/code_templates/appraiso_utc_logging_standards.md)  
* 🗄️ [Database Timezone SQL Validator (`validate_cloud_sql_timezone.sql`)](./CIS_8.4/scripts/validate_cloud_sql_timezone.sql)  
* 🛠️ [GCE VM Time Sync Provisioner (`apply_vm_time_sync_gcloud.ps1`)](./CIS_8.4/scripts/apply_vm_time_sync_gcloud.ps1)  
* ⚙️ [Hardened Chrony NTP Config Script for Linux VMs (`configure_linux_ntp_chrony.sh`)](./CIS_8.4/scripts/configure_linux_ntp_chrony.sh)  
* 🔍 [Live Time Sync & Clock Drift Audit Script (`audit_time_synchronization.ps1`)](./CIS_8.4/scripts/audit_time_synchronization.ps1)  

👉 **[`CIS8Files/CIS_8.5/`](./CIS_8.5/)** — [🌟 Start Here (CIS 8.5 Master Cheat Sheet)](./CIS_8.5/START_HERE.md)  
* 📄 **[Download CIS 8.5 Word Doc (`Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.docx`)](./CIS_8.5/Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.html`)](./CIS_8.5/Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.html)**  
* [Detailed Audit Log Policy & Specification (`DETAILED_AUDIT_LOG_POLICY_AND_SPECIFICATION.md`)](./CIS_8.5/DETAILED_AUDIT_LOG_POLICY_AND_SPECIFICATION.md)  
* [The 7 Mandatory Forensic Attributes Matrix (`MANDATORY_LOG_FIELDS_MATRIX.csv`)](./CIS_8.5/MANDATORY_LOG_FIELDS_MATRIX.csv)  
* 🏗️ [Terraform Log Sink to SIEM Blueprint (`terraform/main.tf`)](./CIS_8.5/terraform/main.tf)  
* ⚡ [1-Click Log Sink to SIEM Creator (`create_detailed_audit_sink_to_siem.ps1`)](./CIS_8.5/scripts/create_detailed_audit_sink_to_siem.ps1)  
* 🔍 [Live Detailed Log Attributes Audit Script (`verify_detailed_audit_logs.ps1`)](./CIS_8.5/scripts/verify_detailed_audit_logs.ps1)  

👉 **[`CIS8Files/CIS_8.6/`](./CIS_8.6/)** — [🌟 Start Here (CIS 8.6 Master Cheat Sheet)](./CIS_8.6/START_HERE.md)  
* 📄 **[Download CIS 8.6 Word Doc (`Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.docx`)](./CIS_8.6/Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.html`)](./CIS_8.6/Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.html)**  
* [DNS Query Logging Policy & Specification (`DNS_QUERY_LOGGING_POLICY_AND_SPECIFICATION.md`)](./CIS_8.6/DNS_QUERY_LOGGING_POLICY_AND_SPECIFICATION.md)  
* [DNS Logging Requirements Matrix (`DNS_LOGGING_MATRIX.csv`)](./CIS_8.6/DNS_LOGGING_MATRIX.csv)  
* 🏗️ [Terraform Cloud DNS Policy & Sink Blueprint (`terraform/main.tf`)](./CIS_8.6/terraform/main.tf)  
* ⚡ [1-Click Cloud DNS Policy Activator (`enable_cloud_dns_logging.ps1`)](./CIS_8.6/scripts/enable_cloud_dns_logging.ps1)  
* 🔍 [Live Cloud DNS Query Logging Audit Script (`audit_dns_query_logging.ps1`)](./CIS_8.6/scripts/audit_dns_query_logging.ps1)  

👉 **[`CIS8Files/CIS_8.7/`](./CIS_8.7/)** — [🌟 Start Here (CIS 8.7 Master Cheat Sheet)](./CIS_8.7/START_HERE.md)  
* 📄 **[Download CIS 8.7 Word Doc (`Appraiso_CIS_8.7_Collect_URL_Request_Audit_Logs.docx`)](./CIS_8.7/Appraiso_CIS_8.7_Collect_URL_Request_Audit_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.7_Collect_URL_Request_Audit_Logs.html`)](./CIS_8.7/Appraiso_CIS_8.7_Collect_URL_Request_Audit_Logs.html)**  
* [URL Request Logging Policy & Specification (`URL_REQUEST_LOGGING_POLICY_AND_SPECIFICATION.md`)](./CIS_8.7/URL_REQUEST_LOGGING_POLICY_AND_SPECIFICATION.md)  
* [URL Request Logging Requirements Matrix (`URL_LOGGING_REQUIREMENTS_MATRIX.csv`)](./CIS_8.7/URL_LOGGING_REQUIREMENTS_MATRIX.csv)  
* 🏗️ [Terraform Cloud Armor WAF & Sink Blueprint (`terraform/main.tf`)](./CIS_8.7/terraform/main.tf)  
* ⚡ [1-Click URL Request Logging Activator (`enable_url_request_logging.ps1`)](./CIS_8.7/scripts/enable_url_request_logging.ps1)  
* 🔍 [Live URL Request Logging Audit Script (`audit_url_request_logging.ps1`)](./CIS_8.7/scripts/audit_url_request_logging.ps1)  

👉 **[`CIS8Files/CIS_8.8/`](./CIS_8.8/)** — [🌟 Start Here (CIS 8.8 Master Cheat Sheet)](./CIS_8.8/START_HERE.md)  
* 📄 **[Download CIS 8.8 Word Doc (`Appraiso_CIS_8.8_Collect_Command_Line_Audit_Logs.docx`)](./CIS_8.8/Appraiso_CIS_8.8_Collect_Command_Line_Audit_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.8_Collect_Command_Line_Audit_Logs.html`)](./CIS_8.8/Appraiso_CIS_8.8_Collect_Command_Line_Audit_Logs.html)**  
* [Command-Line Logging Policy & Specification (`COMMAND_LINE_LOGGING_POLICY_AND_SPECIFICATION.md`)](./CIS_8.8/COMMAND_LINE_LOGGING_POLICY_AND_SPECIFICATION.md)  
* [Command-Line Logging Requirements Matrix (`COMMAND_LINE_LOGGING_MATRIX.csv`)](./CIS_8.8/COMMAND_LINE_LOGGING_MATRIX.csv)  
* 🐧 [Hardened Linux auditd Rules (`configs/cis8_8_auditd.rules`)](./CIS_8.8/configs/cis8_8_auditd.rules)  
* ☁️ [Google Cloud Ops Agent Ingestion Config (`configs/ops_agent_auditd_config.yaml`)](./CIS_8.8/configs/ops_agent_auditd_config.yaml)  
* 🪟 [Windows Event 4688 & PowerShell Registry Config (`configs/enable_powershell_scriptblock_logging.reg`)](./CIS_8.8/configs/enable_powershell_scriptblock_logging.reg)  
* 🏗️ [Terraform Log Sink to SIEM Blueprint (`terraform/main.tf`)](./CIS_8.8/terraform/main.tf)  
* ⚡ [1-Click Command-Line Logging Activator (`enable_command_line_logging.ps1`)](./CIS_8.8/scripts/enable_command_line_logging.ps1)  
* 🔍 [Live Command-Line Logging Audit Script (`audit_command_line_logging.ps1`)](./CIS_8.8/scripts/audit_command_line_logging.ps1)  

👉 **[`CIS8Files/CIS_8.9/`](./CIS_8.9/)** — [🌟 Start Here (CIS 8.9 Master Cheat Sheet)](./CIS_8.9/START_HERE.md)  
* 📄 **[Download CIS 8.9 Word Doc (`Appraiso_CIS_8.9_Centralize_Audit_Logs.docx`)](./CIS_8.9/Appraiso_CIS_8.9_Centralize_Audit_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.9_Centralize_Audit_Logs.html`)](./CIS_8.9/Appraiso_CIS_8.9_Centralize_Audit_Logs.html)**  
* [Centralized Logging Architecture & Policy (`CENTRALIZED_LOGGING_ARCHITECTURE_AND_POLICY.md`)](./CIS_8.9/CENTRALIZED_LOGGING_ARCHITECTURE_AND_POLICY.md)  
* [The 13 Log Filters & SIEM Mapping Register (`LOG_FILTER_SPECIFICATION_AND_SIEM_MAPPING.csv`)](./CIS_8.9/LOG_FILTER_SPECIFICATION_AND_SIEM_MAPPING.csv)  
* 🏗️ [Terraform Cross-Project Central Sinks Blueprint (`terraform/main.tf`)](./CIS_8.9/terraform/main.tf)  
* 🔍 [Live Centralized Log Sinks Audit Script (`verify_centralized_logging.ps1`)](./CIS_8.9/scripts/verify_centralized_logging.ps1)  

👉 **[`CIS8Files/CIS_8.10/`](./CIS_8.10/)** — [🌟 Start Here (CIS 8.10 Master Cheat Sheet)](./CIS_8.10/START_HERE.md)  
* 📄 **[Download CIS 8.10 Word Doc (`Appraiso_CIS_8.10_Retain_Audit_Logs.docx`)](./CIS_8.10/Appraiso_CIS_8.10_Retain_Audit_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.10_Retain_Audit_Logs.html`)](./CIS_8.10/Appraiso_CIS_8.10_Retain_Audit_Logs.html)**  
* [Audit Log Retention Policy & Lifecycle (`AUDIT_LOG_RETENTION_POLICY_AND_LIFECYCLE.md`)](./CIS_8.10/AUDIT_LOG_RETENTION_POLICY_AND_LIFECYCLE.md)  
* 💬 [MSXI Retention Alignment & Questions (`MSXI_RETENTION_ALIGNMENT_AND_QUESTIONS.md`)](./CIS_8.10/MSXI_RETENTION_ALIGNMENT_AND_QUESTIONS.md)  
* [Retention Schedule & Lifecycle Matrix (`RETENTION_SCHEDULE_AND_LIFECYCLE_MATRIX.csv`)](./CIS_8.10/RETENTION_SCHEDULE_AND_LIFECYCLE_MATRIX.csv)  
* 🏗️ [Terraform 400-Day Bucket Lock & Lifecycle Blueprint (`terraform/main.tf`)](./CIS_8.10/terraform/main.tf)  
* ⚖️ [Legal Hold Management Script (`manage_legal_hold.ps1`)](./CIS_8.10/scripts/manage_legal_hold.ps1)  
* 🔍 [Live Retention Compliance Audit Script (`audit_log_retention_compliance.ps1`)](./CIS_8.10/scripts/audit_log_retention_compliance.ps1)  

👉 **[`CIS8Files/CIS_8.11/`](./CIS_8.11/)** — [📋 Automated Implementation Plan & Wish List](./CIS_8.11/IMPLEMENTATION_PLAN_AND_WISHLIST.md)  
* 🔊 [Spoken Audio Walkthrough (`CIS_8.11_Audio_Walkthrough.wav`)](./CIS_8.11/CIS_8.11_Audio_Walkthrough.wav)  

👉 **[`CIS8Files/CIS_8.12/`](./CIS_8.12/)** — [🌟 Start Here (CIS 8.12 Master Cheat Sheet)](./CIS_8.12/START_HERE.md)  
* 💬 **[MSXI Service Provider Clarity Questions Guide (`MSXI_SERVICE_PROVIDER_CLARITY_GUIDE.md`)](./CIS_8.12/MSXI_SERVICE_PROVIDER_CLARITY_GUIDE.md)**  
* 📄 **[Download CIS 8.12 Word Doc (`Appraiso_CIS_8.12_Collect_Service_Provider_Logs.docx`)](./CIS_8.12/Appraiso_CIS_8.12_Collect_Service_Provider_Logs.docx)**  
* 🌐 **[View Printable HTML/PDF (`Appraiso_CIS_8.12_Collect_Service_Provider_Logs.html`)](./CIS_8.12/Appraiso_CIS_8.12_Collect_Service_Provider_Logs.html)**  
* [Service Provider Logging Policy & Shared Responsibility (`SERVICE_PROVIDER_LOGGING_POLICY.md`)](./CIS_8.12/SERVICE_PROVIDER_LOGGING_POLICY.md)  
* [Service Provider Inventory Matrix (`SERVICE_PROVIDER_LOG_INVENTORY.csv`)](./CIS_8.12/SERVICE_PROVIDER_LOG_INVENTORY.csv)  
* 🏗️ [Terraform Provider Logs Sink Blueprint (`terraform/main.tf`)](./CIS_8.12/terraform/main.tf)  
* 🔍 [Live Service Provider Logs Audit Script (`audit_service_provider_logs.ps1`)](./CIS_8.12/scripts/audit_service_provider_logs.ps1)  

---

## Quick 1-Click Testing Scripts for Your GCP Project

Run these safe, read-only PowerShell commands to test your live project and generate auditor evidence:

### 1. Test Live Log Collection (CIS 8.2):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.2\scripts\verify_live_log_collection.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.2_LIVE_COLLECTION_EVIDENCE.csv` and `CIS_8.2_LIVE_COLLECTION_AUDIT_REPORT.md`.*

### 2. Test Storage Adequacy & 400-Day Retention Lock (CIS 8.3):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.3\scripts\audit_log_storage_and_retention.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.3_STORAGE_RETENTION_EVIDENCE.csv` and `CIS_8.3_STORAGE_AUDIT_REPORT.md`.*

### 3. Test Time Synchronization & Measure Clock Drift (CIS 8.4):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.4\scripts\audit_time_synchronization.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.4_TIME_SYNC_EVIDENCE.csv` and `CIS_8.4_TIME_SYNC_AUDIT_REPORT.md`.*

### 4. Test Detailed Audit Log Attributes (CIS 8.5):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.5\scripts\verify_detailed_audit_logs.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.5_DETAILED_LOGS_EVIDENCE.csv` and `CIS_8.5_DETAILED_LOGS_AUDIT_REPORT.md`.*

### 5. Test DNS Query Logging & Server Policy (CIS 8.6):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.6\scripts\audit_dns_query_logging.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.6_DNS_LOGGING_EVIDENCE.csv` and `CIS_8.6_DNS_LOGGING_AUDIT_REPORT.md`.*

### 6. Test URL Request Logging & Cloud Armor WAF (CIS 8.7):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.7\scripts\audit_url_request_logging.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.7_URL_LOGGING_EVIDENCE.csv` and `CIS_8.7_URL_LOGGING_AUDIT_REPORT.md`.*

### 7. Test Command-Line Audit Logging & Ops Agent (CIS 8.8):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.8\scripts\audit_command_line_logging.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.8_CMDLINE_LOGGING_EVIDENCE.csv` and `CIS_8.8_CMDLINE_LOGGING_AUDIT_REPORT.md`.*

### 8. Test Centralized Log Sinks & Destinations (CIS 8.9):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.9\scripts\verify_centralized_logging.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.9_CENTRALIZED_LOGGING_EVIDENCE.csv` and `CIS_8.9_CENTRALIZED_LOGGING_AUDIT_REPORT.md`.*

### 9. Test Audit Log Retention Compliance & Bucket Lock (CIS 8.10):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.10\scripts\audit_log_retention_compliance.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.10_RETENTION_EVIDENCE.csv` and `CIS_8.10_RETENTION_AUDIT_REPORT.md`.*

### 10. Test Service Provider Logs & Telemetry (CIS 8.12):
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.12\scripts\audit_service_provider_logs.ps1" -ProjectId "newaiproject-510015"
```
*Generates `CIS_8.12_SERVICE_PROVIDER_EVIDENCE.csv` and `CIS_8.12_SERVICE_PROVIDER_AUDIT_REPORT.md`.*

---

## Submittable Compliance Documentation (.docx)
To regenerate or update the master Word submission document at any time:
```bash
python d:\appraiso-demo\CIS8Files\generate_cis8_word_document.py
```
Outputs: **`Appraiso_CIS_8_Audit_Log_Management_Process_and_Evidence.docx`**
