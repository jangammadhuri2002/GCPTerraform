# Appraiso Enterprise Security Governance
## CIS Control 8: Audit Log Management — Safeguard 8.8: Collect Command-Line Audit Logs

**Document ID:** POL-SEC-CIS-8.8  
**Version:** 1.0  
**Effective Date:** November 11, 2026  
**Classification:** Confidential — Internal & Auditor Access Only  
**Compliance Framework:** CIS Controls v8.1 (Safeguard 8.8, Implementation Group 2 - IG2), SOC 2 Type II (CC6.6, CC6.8, CC7.2), ISO 27001:2022 (Control 8.15), PCI DSS v4.0 (Req 10.2.1.2), MITRE ATT&CK (T1059)  
**Target Environments:**
* **DEV:** `newaiproject-510015`
* **NPD / UAT:** `smart-audit-engine-npd`
* **PROD:** `smart-audit-engine-prd`

---

## 1. Executive Summary & Purpose

CIS Safeguard 8.8 mandates that organizations **"Collect command-line audit logs. Example implementations include collecting audit logs from local systems, such as Sysmon, auditd, or PowerShell logging."**

Modern adversaries and compromised insiders increasingly abuse legitimate system utilities and command interpreters—a technique known as *Living-off-the-Land (LotL)*—to perform reconnaissance, elevate privileges, disable defenses, and stage data for exfiltration. Logging simply that a process like `powershell.exe`, `bash`, `cmd.exe`, or `gcloud` was launched is completely insufficient; security teams and forensic investigators must capture the **full command-line string**, including all arguments, switches, parent process details, working directories, and executing security principals.

This policy establishes the technical standards, operating system configurations, Google Cloud Platform telemetry capture pipelines, and MSXI LevelBlue SIEM forwarding mechanisms required to satisfy CIS Safeguard 8.8 across all Appraiso computing environments.

---

## 2. Scope & Applicability

This standard applies to all computing workloads, administrative interfaces, and container runtimes within Appraiso:
1. **Linux Virtual Machines (Compute Engine):** Kernel-level command execution via Linux Audit Daemon (`auditd`) tracking `execve` and `execveat` system calls.
2. **Windows Virtual Machines (Compute Engine):** Process Creation Auditing with Command Line Process Details (Event ID 4688) and PowerShell Script Block Logging (Event ID 4104).
3. **Google Cloud Ops Agent Ingestion:** Forwarding OS-level audit logs into Google Cloud Logging.
4. **Google Cloud Administrative CLI & Cloud Shell:** Audit logs capturing all administrative `gcloud`, Terraform, and API invocations altering cloud resources.
5. **Serverless Container Runtimes (Cloud Run & Cloud Run Jobs):** Container entrypoint execution, command overrides, and job argument auditing.
6. **LevelBlue SIEM Sensor (Pub/Sub Ingestion):** Real-time forwarding of all process and command telemetry for MITRE ATT&CK correlation.

---

## 3. Mandatory Command-Line Forensic Attributes

For every command line invocation across Linux, Windows, or Cloud Management interfaces, Appraiso mandates the capture of the following 8 forensic attributes:

| Field | Description | Linux (`auditd`) Source | Windows Event Source | GCP Cloud Audit Source |
| :--- | :--- | :--- | :--- | :--- |
| **Command-Line String** | Complete executable and arguments | `a0`, `a1`, `a2` (in `EXECVE`) | Event 4688 (`CommandLine`) | `protoPayload.request` / `protoPayload.methodName` |
| **Executing Principal** | Real & effective User ID / Email | `uid`, `euid`, `auid` | Event 4688 (`SubjectUserName`) | `protoPayload.authenticationInfo.principalEmail` |
| **Process Name** | Executable name or binary path | `comm`, `exe` | Event 4688 (`NewProcessName`) | `protoPayload.serviceName` |
| **Process ID (PID)** | Operating system process identifier | `pid` | Event 4688 (`NewProcessId`) | `resource.labels.instance_id` / `job_id` |
| **Parent Process** | Name and PID of parent process | `ppid` | Event 4688 (`ParentProcessName`) | Caller identity or orchestration pipeline |
| **Working Directory** | Execution directory path | `cwd` (in `CWD` record) | Process context | Context path |
| **Timestamp (UTC)** | UTC ISO 8601 execution time | `msg=audit(epoch.msec)` | System Time (UTC) | `timestamp` (Microsecond UTC) |
| **Exit Code / Status** | Success or failure return code | `exit` (in `SYSCALL`) | Process Termination (Event 4689) | `protoPayload.status` (Code 0 = OK) |

---

## 4. Technical Architecture & Telemetry Flow

```
┌─────────────────────────────────┐   ┌─────────────────────────────────┐   ┌─────────────────────────────────┐
│     Linux Compute Engine VMs    │   │    Windows Compute Engine VMs   │   │    Google Cloud CLI / Admin     │
│  ├── auditd (execve rules)      │   │  ├── Process Creation (4688)    │   │  ├── gcloud & Cloud Shell       │
│  └── /var/log/audit/audit.log   │   │  └── PowerShell Block (4104)    │   │  └── Cloud Audit Admin Activity │
└─────────────────────────────────┘   └─────────────────────────────────┘   └─────────────────────────────────┘
                 │                                     │                                     │
                 ▼                                     ▼                                     │
┌────────────────────────────────────────────────────────┐                                   │
│           Google Cloud Ops Agent Ingestion             │                                   │
│      (Forwards OS Event Streams to Cloud Logging)      │                                   │
└────────────────────────────────────────────────────────┘                                   │
                 │                                                                           │
                 └──────────────────────────────┬────────────────────────────────────────────┘
                                                │
                                                ▼
                               ┌─────────────────────────────────┐
                               │       Google Cloud Logging      │
                               │          (Log Router)           │
                               └─────────────────────────────────┘
                                                │
                                                ▼ (Sink: sk-appraiso-cmdline-to-siem)
                               ┌─────────────────────────────────┐
                               │   Cloud Pub/Sub Security Topic  │
                               │  (siem-levelblue-audit-logs)    │
                               └─────────────────────────────────┘
                                                │
                                                ▼
                               ┌─────────────────────────────────┐
                               │   MSXI LevelBlue SIEM Sensor    │
                               │  (MITRE ATT&CK T1059 Analytics) │
                               └─────────────────────────────────┘
```

1. **Host-Level Instrumentation:**
   - **Linux Hosts:** The Linux Audit Daemon (`auditd`) is configured with kernel rules `-a always,exit -F arch=b64 -S execve,execveat -k command_execution`. The Google Cloud Ops Agent streams `/var/log/audit/audit.log` into Cloud Logging under `logName:"projects/.../logs/auditd"`.
   - **Windows Hosts:** Local Security Policy or Group Policy enables *Audit Process Creation* with the sub-setting *Include command line in process creation events* (Event ID 4688). PowerShell Script Block Logging (Event ID 4104) is enabled via registry. Cloud Ops Agent collects Windows Security & PowerShell operational logs.
2. **Cloud API & Administrative CLI Instrumentation:**
   - GCP Cloud Audit Logs automatically capture all `gcloud` and Cloud Shell management commands mutating infrastructure as Admin Activity logs (`cloudaudit.googleapis.com/activity`).
3. **Log Router Aggregation:**
   - The project Log Router sink `sk-appraiso-cmdline-to-siem` filters all command-line, process creation, and serverless job execution events.
4. **Real-Time SIEM Ingestion:**
   - The sink publishes directly into the central LevelBlue Pub/Sub topic in `smart-audit-engine-prd`.
   - MSXI LevelBlue SIEM matches events against MITRE ATT&CK T1059 rules.

---

## 5. Security Threat Hunting & Detection Scenarios (MITRE ATT&CK)

The MSXI LevelBlue SIEM sensor parses command-line logs against high-severity security detection signatures:

### 5.1 Obfuscated & Encoded PowerShell Execution (T1059.001)
* **Trigger:** Command line containing `-enc`, `-EncodedCommand`, `FromBase64String`, `IEX`, `Invoke-Expression`, or `DownloadString`.
* **Severity:** Critical.
* **Alert Action:** Immediate SOC alert; automated VM host isolation.

### 5.2 Living-off-the-Land Reconnaissance & Discovery (T1082 / T1033)
* **Trigger:** Rapid sequential execution of system discovery commands within 60 seconds (`whoami`, `id`, `uname -a`, `net localgroup`, `ipconfig /all`, `arp -a`, `route print`).
* **Severity:** Medium / High.
* **Alert Action:** Incident ticket generated; LevelBlue correlates against IP threat history.

### 5.3 Unauthorized Privilege Escalation (T1548)
* **Trigger:** Execution of `sudo`, `su -`, `chmod +s`, `setuid`, or Windows token manipulation tools (`psexec`, `runas`).
* **Severity:** High.
* **Alert Action:** Immediate alert dispatched to Appraiso Security Operations.

### 5.4 Lateral Movement & Remote Tool Download (T1105)
* **Trigger:** Command lines invoking network fetch utilities (`curl http://... | bash`, `wget`, `certutil.exe -urlcache -split -f`, `Invoke-WebRequest`).
* **Severity:** Critical.
* **Alert Action:** Automated block and investigation ticket opened in LevelBlue.

---

## 6. Sensitive Data Handling & Secret Masking

Command lines frequently risk exposing inadvertently passed credentials, API keys, or database passwords:
1. **Developer Prohibition:** Application code, CI/CD scripts, and admin workflows are strictly forbidden from passing secrets via command-line arguments (e.g., `mysql -pSECRET` or `curl -H "Authorization: Bearer <TOKEN>"`). Secrets must be injected via Google Secret Manager, environment variables, or protected files.
2. **Ops Agent Redaction:** Where applicable, Cloud Ops Agent fluentbit filters mask strings matching `password=`, `token=`, and `api_key=`.
3. **Immutability:** Process audit logs inherit the 400-day Bucket Lock policy in Cloud Storage (CIS 8.3).

---

## 7. Compliance Verification & Continuous Monitoring

1. **Automated Verification:** The PowerShell audit script `audit_command_line_logging.ps1` runs weekly across all projects to verify auditd rules, Windows event logging, Ops Agent configuration, and SIEM sink status.
2. **Annual Review:** This standard is reviewed and signed off annually by the Lead Security Architect and CISO.
