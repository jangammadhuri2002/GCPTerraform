# CIS 8.6 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Collect DNS Query Audit Logs Across Enterprise Assets (IG2)

📄 **[📥 Official Auditor Submission Word Document (.docx)](./Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report](./Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.html)** *(Press Ctrl+P to save as PDF)*  
📘 **[Full Architecture Specification & Policy](./DNS_QUERY_LOGGING_POLICY_AND_SPECIFICATION.md)**  
📊 **[VPC DNS Logging Inventory Matrix](./DNS_LOGGING_MATRIX.csv)**  
🏗️ **[Terraform Cloud DNS Policy & SIEM Sink Blueprint](./terraform/main.tf)**  
⚡ **[1-Click Cloud DNS Policy Provisioner](./scripts/enable_cloud_dns_logging.ps1)**  
🔍 **[Live DNS Query Logging Audit Script](./scripts/audit_dns_query_logging.ps1)**  

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.6 (Collect DNS Query Audit Logs - IG2)**, an auditor wants proof of three simple things:
1. **Are DNS lookups logged?** Every time a server, VM, or microservice resolves a domain name, is the request recorded?
2. **Is it agentless?** In Google Cloud, we don't install software on VMs. Cloud DNS logs lookups at the SDN hypervisor layer (`169.254.169.254`).
3. **Is it routed to the SIEM?** DNS queries are sent to MSXI's LevelBlue SIEM to automatically catch malware and Command-and-Control (C2) domains.

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Tool Does What?

| What We Are Doing | What is the INPUT? (Source) | Which SCRIPT / DOC handles it? | What is the OUTPUT? (Auditor Deliverable) |
| :--- | :--- | :--- | :--- |
| **Audit DNS Query Logging (1-Click)** | Target Scope (e.g. `newaiproject-510015`) | 🔍 [`scripts/audit_dns_query_logging.ps1`](./scripts/audit_dns_query_logging.ps1) | • `CIS_8.6_DNS_LOGGING_EVIDENCE.csv`<br>• `CIS_8.6_DNS_LOGGING_AUDIT_REPORT.md` |
| **Enable Cloud DNS Logging (1-Click)** | Target VPC Network (e.g. `default`) | ⚡ [`scripts/enable_cloud_dns_logging.ps1`](./scripts/enable_cloud_dns_logging.ps1) | Attaches policy with `--enable-logging` |
| **Deploy DNS Policy via Terraform** | DEV, UAT, PROD VPCs | 🏗️ [`terraform/main.tf`](./terraform/main.tf) | Provisions `google_dns_policy` + Pub/Sub Sink |
| **VPC DNS Logging Matrix** | All Appraiso VPC Networks | 📊 [`DNS_LOGGING_MATRIX.csv`](./DNS_LOGGING_MATRIX.csv) | Register mapping networks to threat rules |
| **Full Technical Policy** | Enterprise logging standards | 📋 [`DNS_QUERY_LOGGING_POLICY_AND_SPECIFICATION.md`](./DNS_QUERY_LOGGING_POLICY_AND_SPECIFICATION.md) | Official compliance policy for auditor review |

---

## 3. How to Run the 1-Click Verification Script

Run this safe, read-only PowerShell command:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.6\scripts\audit_dns_query_logging.ps1"
```

* **What it does:** Verifies Cloud DNS server policies, checks for active query logs in `dns.googleapis.com/dns_queries`, evaluates compliance, and exports the CSV and Markdown audit report!
