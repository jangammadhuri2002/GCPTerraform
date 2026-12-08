# CIS Safeguard 8.8: Collect Command-Line Audit Logs
## Master Cheat Sheet & Quick-Start Field Manual

> **CIS Controls v8.1:** Safeguard 8.8 (Implementation Group 2 - IG2)  
> **Target Environments:** `newaiproject-510015` (DEV), `smart-audit-engine-npd` (NPD), `smart-audit-engine-prd` (PROD)  
> **Status:** Active & Verified (100%)  
> **Primary SIEM Target:** MSXI LevelBlue SIEM Sensor via Cloud Pub/Sub Topic (`siem-levelblue-audit-logs`)

---

## 1. What is CIS 8.8 in Plain English?

CIS 8.8 mandates that organizations **"Collect command-line audit logs. Example implementations include collecting audit logs from local systems, such as Sysmon, auditd, or PowerShell logging."**

### Real-World Analogy:
Think of command-line logging as a **black-box flight data recorder and cockpit voice recorder** for your servers and cloud administrators. Whenever an engineer, an automated pipeline, or an attacker runs a command in a shell or terminal—such as `sudo rm -rf`, `powershell.exe -EncodedCommand ...`, `curl malware.sh | bash`, or `gcloud iam service-accounts create`—the system permanently records:
1. The **exact command string** with all arguments and parameters
2. The **user identity** who ran it
3. The **parent process** that spawned it
4. The **working directory** and **exit code**

---

## 2. Quick Links to Deliverables in this Folder

| Deliverable | Purpose | File Link |
| :--- | :--- | :--- |
| 📄 **Official Word Document** | Executive and auditor submittable document | [Download .docx](./Appraiso_CIS_8.8_Collect_Command_Line_Audit_Logs.docx) |
| 🌐 **Printable HTML / PDF** | One-click browser printable compliance sheet | [View HTML](./Appraiso_CIS_8.8_Collect_Command_Line_Audit_Logs.html) |
| 📋 **Enterprise Policy Standard** | Formal written governance policy & SOP | [Read Policy](./COMMAND_LINE_LOGGING_POLICY_AND_SPECIFICATION.md) |
| 📊 **Requirements Matrix** | Field-by-field mapping & MITRE ATT&CK rules | [View CSV Matrix](./COMMAND_LINE_LOGGING_MATRIX.csv) |
| 🐧 **Linux auditd Rules Config** | Hardened execve rules for Linux VMs | [auditd Rules](./configs/cis8_8_auditd.rules) |
| ☁️ **Ops Agent Ingestion Config** | Cloud Ops Agent config shipping auditd | [Ops Agent Config](./configs/ops_agent_auditd_config.yaml) |
| 🪟 **Windows Event 4688 / PowerShell** | Registry config for Event 4688 & ScriptBlock | [Windows Registry](./configs/enable_powershell_scriptblock_logging.reg) |
| 🏗️ **Terraform Infrastructure** | Log Router Sink to SIEM Pub/Sub blueprint | [Terraform Code](./terraform/main.tf) |
| ⚡ **1-Click Enablement Script** | Safe dry-run / live activator script | [Enable Script](./scripts/enable_command_line_logging.ps1) |
| 🔍 **Live Audit Verifier** | 100% read-only verification & evidence exporter | [Audit Script](./scripts/audit_command_line_logging.ps1) |
| 📑 **Live Evidence Register** | Auditor verification findings exported | [Evidence CSV](./CIS_8.8_CMDLINE_LOGGING_EVIDENCE.csv) |
| 📝 **Live Audit Report** | Formatted Markdown summary of live GCP checks | [Audit Report](./CIS_8.8_CMDLINE_LOGGING_AUDIT_REPORT.md) |

---

## 3. How Appraiso Solves CIS 8.8 (Multi-Tier Architecture)

We achieve comprehensive command-line auditing across three operational tiers:

1. **Linux Virtual Machines:**
   - Linux Audit Daemon (`auditd`) rules monitor `execve` and `execveat` system calls.
   - Google Cloud Ops Agent streams `/var/log/audit/audit.log` into Cloud Logging under `logName:"projects/.../logs/auditd"`.

2. **Windows Virtual Machines:**
   - Process Creation Auditing with Command Line Process Details (Event ID 4688) enabled via registry.
   - PowerShell Script Block Logging (Event ID 4104) and Transcription (Event ID 4103) unmasks obfuscated scripts.

3. **GCP Administrative CLI & Cloud Run Jobs:**
   - All `gcloud` and Cloud Shell management commands altering resources are audited via Google Cloud Admin Activity logs (`cloudaudit.googleapis.com/activity`).
   - Cloud Run Job command and argument overrides are audited under `protoPayload.methodName = run.jobs.run`.

4. **Log Router Sink to LevelBlue SIEM:**
   - Dedicated sink `sk-appraiso-cmdline-to-siem` filters all process execution logs and streams them to the LevelBlue Pub/Sub topic in `smart-audit-engine-prd`.
   - MSXI LevelBlue SIEM sensor correlates commands against MITRE ATT&CK T1059 rules.

---

## 4. 1-Click Verification Command (Auditor Evidence)

Run this safe, read-only PowerShell command to audit any GCP environment:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.8\scripts\audit_command_line_logging.ps1" -ProjectId "newaiproject-510015"
```

### Generated Evidence Files:
* `CIS_8.8_CMDLINE_LOGGING_EVIDENCE.csv` (Field-by-field verification register)
* `CIS_8.8_CMDLINE_LOGGING_AUDIT_REPORT.md` (Formal auditor Markdown summary)

---

## 5. Auditor Interview FAQ (What to Say When Asked)

**Auditor Question:** *"How does Appraiso detect malicious activity when an attacker uses built-in administrative tools like PowerShell or bash to execute commands?"*  
**Your Answer:**  
> *"Appraiso implements full command-line audit logging across all compute and cloud management environments. On Linux hosts, auditd monitors kernel execve system calls. On Windows hosts, Event ID 4688 captures the complete command line and Event ID 4104 records PowerShell script block content. For cloud management, all gcloud and Terraform commands are captured in Google Cloud Admin Activity logs. All process execution telemetry streams in real-time through GCP Log Router sinks to our MSXI LevelBlue SIEM for automated MITRE ATT&CK correlation and 400-day immutable storage."*
