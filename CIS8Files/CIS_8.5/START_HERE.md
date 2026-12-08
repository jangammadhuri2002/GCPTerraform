# CIS 8.5 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Collect Detailed Audit Logs Across Enterprise Assets (IG2)

📄 **[📥 Official Auditor Submission Word Document (.docx)](./Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report](./Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.html)** *(Press Ctrl+P to save as PDF)*  
📘 **[Full Architecture Specification & Policy](./DETAILED_AUDIT_LOG_POLICY_AND_SPECIFICATION.md)**  
📊 **[The 7 Mandatory Log Attributes Register](./MANDATORY_LOG_FIELDS_MATRIX.csv)**  
🏗️ **[Terraform Log Sink to SIEM Pub/Sub](./terraform/main.tf)**  
⚡ **[1-Click Log Sink to SIEM Creator](./scripts/create_detailed_audit_sink_to_siem.ps1)**  
🔍 **[Live Detailed Audit Log Verifier Script](./scripts/verify_detailed_audit_logs.ps1)**  

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.5 (Collect Detailed Audit Logs - IG2)**, an auditor wants proof that your logs are **NOT just vague notes** like *"A file was changed"*. 

Instead, every log routed to your SIEM must contain the **7 Mandatory Attributes** of a full forensic envelope:
1. **Timestamp:** Exact millisecond in UTC (`2026-11-10T14:15:30.120Z`).
2. **Source Address:** The client / user IP address (`callerIp` or `remoteIp`).
3. **Destination Address / Target:** What service was touched (`storage.googleapis.com` or Cloud Run URL).
4. **Username / Actor:** Who did it (`principalEmail` or `userId`).
5. **Action / Method:** What action was run (`storage.objects.get` or `google.cloud.run.v2.Jobs.RunJob`).
6. **Outcome / Status:** Did it succeed or fail? (HTTP 200, HTTP 403, or gRPC Code 0).
7. **Client User-Agent:** What software or browser did they use?

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Tool Does What?

| What We Are Doing | What is the INPUT? (Source) | Which SCRIPT / DOC handles it? | What is the OUTPUT? (Auditor Deliverable) |
| :--- | :--- | :--- | :--- |
| **Deploy Log Sink to SIEM (Terraform)** | DEV, UAT, PROD Projects | 🏗️ [`terraform/main.tf`](./terraform/main.tf) | Provisions GCP Log Sink with Cloud Run & Audit filter |
| **Create Log Sink to SIEM (1-Click)** | Target Project Scope | ⚡ [`scripts/create_detailed_audit_sink_to_siem.ps1`](./scripts/create_detailed_audit_sink_to_siem.ps1) | Automatically creates the sink routing to Pub/Sub |
| **Verify Detailed Audit Logs (1-Click)** | Target Scope (e.g. `newaiproject-510015`) | 🔍 [`scripts/verify_detailed_audit_logs.ps1`](./scripts/verify_detailed_audit_logs.ps1) | • `CIS_8.5_DETAILED_LOGS_EVIDENCE.csv`<br>• `CIS_8.5_DETAILED_LOGS_AUDIT_REPORT.md` |
| **7 Mandatory Attributes Matrix** | Cloud Storage, SQL, Cloud Run, IAM | 📊 [`MANDATORY_LOG_FIELDS_MATRIX.csv`](./MANDATORY_LOG_FIELDS_MATRIX.csv) | Full mapping of GCP JSON fields to CIS requirements |
| **Full Technical Policy** | Enterprise logging standards | 📋 [`DETAILED_AUDIT_LOG_POLICY_AND_SPECIFICATION.md`](./DETAILED_AUDIT_LOG_POLICY_AND_SPECIFICATION.md) | Official compliance policy for auditor review |

---

## 3. How to Run the 1-Click Verification Script

Run this safe, read-only PowerShell command:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.5\scripts\verify_detailed_audit_logs.ps1"
```

* **What it does:** Queries your live project's audit logs, tests for the presence of all 7 mandatory fields, calculates a compliance score, and outputs the formal CSV and Markdown reports for your auditor!
