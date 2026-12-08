# CIS Safeguard 8.10: Retain Audit Logs
## Master Cheat Sheet & Quick-Start Field Manual

> **CIS Controls v8.1:** Safeguard 8.10 (Implementation Group 3 - IG3)  
> **Target Environments:** `newaiproject-510015` (DEV), `smart-audit-engine-npd` (NPD), `smart-audit-engine-prd` (PROD)  
> **Retention Standard:** **400 Days Immutable** (34,560,000 Seconds — Exceeds CIS 365-day threshold by 35 days)  
> **Status:** Active & Verified (100%)  
> **Primary Archive Target:** Google Cloud Storage (`gs://appraiso-audit-logs-archive-*`) with Bucket Lock

---

## 1. What is CIS 8.10 in Plain English?

CIS 8.10 requires organizations to **"Retain audit logs across enterprise assets for a minimum of 90 days. Example implementations include retaining audit logs for a minimum of 90 days in a local logging service, and 1 year in a central logging system."**

### Real-World Analogy:
Think of audit log retention like a **bank statement archive**. If someone secretly stole money from your account in January, but you only noticed during annual tax filing in December, a 30-day or 60-day bank log is totally useless—the evidence was deleted! 

Industry research shows attackers hide inside corporate systems for **over 200 days** before being detected. By locking all logs for **400 days**, Appraiso ensures forensic investigators can travel back across the entire prior year to uncover the exact date of breach, root cause, and impacted data.

---

## 2. Quick Links to Deliverables in this Folder

| Deliverable | Purpose | File Link |
| :--- | :--- | :--- |
| 📄 **Official Word Document** | Executive and auditor submittable document | [Download .docx](./Appraiso_CIS_8.10_Retain_Audit_Logs.docx) |
| 🌐 **Printable HTML / PDF** | One-click browser printable compliance sheet | [View HTML](./Appraiso_CIS_8.10_Retain_Audit_Logs.html) |
| 📋 **Enterprise Policy Standard** | Formal written governance policy & SOP | [Read Policy](./AUDIT_LOG_RETENTION_POLICY_AND_LIFECYCLE.md) |
| 💬 **MSXI Alignment & Questions** | Ready-to-send questions for MSXI LevelBlue team | [Read Guide](./MSXI_RETENTION_ALIGNMENT_AND_QUESTIONS.md) |
| 📊 **Retention Schedule Matrix** | 22-category retention & tiering matrix | [View CSV Matrix](./RETENTION_SCHEDULE_AND_LIFECYCLE_MATRIX.csv) |
| 🏗️ **Terraform Infrastructure** | 400-day Bucket Lock & tiered lifecycle blueprint | [Terraform Code](./terraform/main.tf) |
| ⚖️ **Legal Hold Management** | SOP script to place/check/release legal holds | [Legal Hold Script](./scripts/manage_legal_hold.ps1) |
| 🔍 **Live Audit Verifier** | 100% read-only verification & evidence exporter | [Audit Script](./scripts/audit_log_retention_compliance.ps1) |
| 📑 **Live Evidence Register** | Auditor verification findings exported | [Evidence CSV](./CIS_8.10_RETENTION_EVIDENCE.csv) |
| 📝 **Live Audit Report** | Formatted Markdown summary of live GCP checks | [Audit Report](./CIS_8.10_RETENTION_AUDIT_REPORT.md) |

---

## 3. How Appraiso Solves CIS 8.10 (Tiered Storage Lifecycle)

We balance rapid investigation speed with cloud cost efficiency through a 4-tier lifecycle:

1. **Hot Tier (Days 0 to 30):**
   - Stored in Google Cloud Logging (`_Default` and `_Required` buckets) and SIEM buffer.
   - Sub-second search for active SOC alerts, real-time dashboards, and triage.

2. **Warm Tier (Days 31 to 90):**
   - Automatically transitioned to Cloud Storage **Nearline** tier (`gs://appraiso-audit-logs-archive-*`).
   - Fast retrieval (< 1 minute) for incident response and operational troubleshooting (~$0.010/GB/month).

3. **Cold / Archive Tier (Days 91 to 400):**
   - Automatically transitioned to Cloud Storage **Coldline/Archive** tier (~$0.0012/GB/month).
   - Protected by an immutable **Google Cloud Storage Bucket Lock** (`retention_period = 34560000` seconds).
   - Once locked, no administrator, root account, or hacker can delete or modify logs.

4. **Automated Destruction (Day 401+):**
   - Secure permanent deletion executed automatically by GCS lifecycle management.
   - Fulfills GDPR Article 5(1)(e) (storage limitation / data minimization).

5. **Legal Hold Override:**
   - In active litigation or regulatory inquiry, authorized staff execute `manage_legal_hold.ps1 -Action PlaceHold` to pause deletion indefinitely.

---

## 4. 1-Click Verification Command (Auditor Evidence)

Run this safe, read-only PowerShell command to audit retention compliance in any GCP environment:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.10\scripts\audit_log_retention_compliance.ps1" -ProjectId "newaiproject-510015"
```

### Generated Evidence Files:
* `CIS_8.10_RETENTION_EVIDENCE.csv` (Field-by-field verification register)
* `CIS_8.10_RETENTION_AUDIT_REPORT.md` (Formal auditor Markdown summary)

---

## 5. Auditor Interview FAQ (What to Say When Asked)

**Auditor Question:** *"How long does Appraiso retain audit logs, and how do you ensure logs are preserved for at least one year without being deleted?"*  
**Your Answer:**  
> *"Appraiso enforces a strict 400-day immutable audit log retention standard across all 22 audit data categories, exceeding the CIS 8.10 1-year requirement by 35 days. In Google Cloud, logs are routed into a centralized archive bucket protected by an irreversible Bucket Lock retention policy (34,560,000 seconds). Logs transition from Hot storage in Cloud Logging to Nearline at day 31, and Coldline at day 91 for cost optimization. Only after day 400 does automated lifecycle deletion occur, unless a Legal Hold is active, which suspends deletion indefinitely."*
