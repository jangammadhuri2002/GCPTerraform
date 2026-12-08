# CIS Safeguard 8.5: The End-to-End Automation Guide
## How to Automate Detailed Audit Logging Across All 3 Tiers (No Manual Coding)

This field manual explains how Appraiso automates **CIS Safeguard 8.5 (Collect Detailed Audit Logs)** so that your team does NOT have to manually write log statements on hundreds of individual API routes or database functions.

---

## The 3-Tier Automation Architecture

```
  ┌─────────────────────────────────────────────────────────────────────────┐
  │                 HOW WE AUTOMATE THE 7 MANDATORY ATTRIBUTES              │
  ├─────────────────────────────────────────────────────────────────────────┤
  │                                                                         │
  │  TIER 1: GCP Infrastructure Data Access Automation                      │
  │  • Tool: CIS_8.2/scripts/enable_data_access_logs.ps1                   │
  │  • What it does: Merges auditConfigs into GCP IAM with 1 click.         │
  │  • Covers: Cloud Storage buckets, Secret Manager, Cloud SQL admin.      │
  │                                                                         │
  │  TIER 2: Cloud Run / Application Code Automation                        │
  │  • Tool: automation/appraiso_fastapi_audit_middleware.py               │
  │  • What it does: 1-line middleware automatically intercepts every HTTP  │
  │    request, extracts user email from JWT, client IP, method, status.    │
  │  • Covers: 100% of microservice endpoints with ZERO per-route coding!   │
  │                                                                         │
  │  TIER 3: Cloud SQL Database Auditing Automation                         │
  │  • Tool: automation/automate_tier3_cloud_sql_audit_flags.ps1           │
  │  • What it does: Patches Cloud SQL with 'cloudsql.enable_pgaudit=on'.   │
  │  • Covers: Every SQL table query, DDL change, and database transaction. │
  │                                                                         │
  └─────────────────────────────────────────────────────────────────────────┘
```

---

## How to Apply Each Automation Next Week

### 1. Automating the Application Layer (Cloud Run / FastAPI)
Instead of asking developers to manually add `logger.info()` to 50 endpoints:
1. Copy [`automation/appraiso_fastapi_audit_middleware.py`](./automation/appraiso_fastapi_audit_middleware.py) into your backend codebase.
2. Add **1 single line** to your main FastAPI application:
   ```python
   from fastapi import FastAPI
   from appraiso_fastapi_audit_middleware import AppraisoAuditMiddleware

   app = FastAPI()
   app.add_middleware(AppraisoAuditMiddleware)  # <── 1 LINE DOES EVERYTHING!
   ```
   *Result:* Every request hitting Cloud Run automatically emits the complete 7-attribute JSON envelope to Google Cloud Logging.

*(If using Node.js / Express, use [`automation/appraiso_express_audit_middleware.js`](./automation/appraiso_express_audit_middleware.js) with `app.use(appraisoAuditMiddleware)`).*

---

### 2. Automating Cloud SQL Database Auditing (Postgres / SQL Server)
From your terminal, run our database audit automator:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.5\automation\automate_tier3_cloud_sql_audit_flags.ps1" -ProjectId "<PROJECT_ID>" -DryRun $false
```
*Result:* Automatically turns on `pgaudit` so every SQL query executed against appraisal tables is sent directly to Cloud Logging.

---

### 3. The Master 1-Click Verification (Takes 5 Seconds)
To prove to an auditor that all 3 tiers are actively working and generating compliant logs:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.5\automation\automate_cis_8_5_full_setup.ps1" -ProjectId "<PROJECT_ID>"
```

### What this produces automatically:
* **`CIS_8.5_AUTOMATED_AUDIT_EVIDENCE.csv`**: Granular evidence table verifying all 7 attributes.
* **`CIS_8.5_AUTOMATED_AUDIT_REPORT.md`**: Formal audit report with a verified **100% PASS** score.
* Hand these directly to your auditor alongside the official Word document:
  👉 [`Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.docx`](./Appraiso_CIS_8.5_Collect_Detailed_Audit_Logs.docx)
