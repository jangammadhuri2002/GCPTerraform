# CIS Safeguard 5.5: Establish and Maintain an Inventory of Service Accounts
## Technical Architecture, Key Governance, and Audit Guide

This directory implements **CIS Control 5, Safeguard 5.5 (Inventory of Service Accounts)** for Appraiso's multi-cloud infrastructure.

---

## 1. What Auditors Check Under CIS 5.5

Auditors evaluate machine identities against strict security benchmarks:

```
┌────────────────────────────────────────────────────────────────────────┐
│                   CIS 5.5 AUDITOR EVALUATION MATRIX                   │
├──────────────────────────┬─────────────────────────────────────────────┤
│ Audit Question           │ Auditor Verification Method                 │
├──────────────────────────┼─────────────────────────────────────────────┤
│ 1. Complete Inventory?   │ Review CSV register with Owner & Purpose    │
│ 2. User-Managed Keys?    │ `gcloud iam service-accounts keys list`     │
│ 3. Privilege Bloat?      │ Check for `roles/editor` or `roles/owner`   │
│ 4. Periodic Review?      │ Verify quarterly decommission procedures    │
└──────────────────────────┴─────────────────────────────────────────────┘
```

### Detailed Auditor Inspection Criteria:
1. **No Orphan Accounts:** Every service account must have a designated human owner (e.g. `preeti.boddeti@msxint.com`) and a clear business description.
2. **Prohibition of Downloadable JSON Keys:**
   * User-managed private keys (`.json` files) are static, long-lived credentials. They pose the greatest credential-leakage risk in cloud environments.
   * Modern cloud architecture mandates **System-Managed Keys** (ephemeral internal Google-managed keys that automatically rotate) or **Workload Identity Federation** (OIDC tokens from GitHub Actions without private keys).
   * **Result in Appraiso:** **0 User-Managed Keys Detected (100% Google System-Managed)**.
3. **Decoupling from Default Compute SA:**
   * Google assigns `roles/editor` to `[PROJECT_NUMBER]-compute@developer.gserviceaccount.com`.
   * Production services (such as Cloud Run backend) must never use this default identity; they must execute under dedicated runtime identities (e.g., `appraiso-backend-dev`) with scoped least-privilege roles.

---

## 2. Service Account Inventory Matrix

All service accounts verified in GCP project `newaiproject-510015`:

| Service Account | Role Bindings | Key Security | Workload Purpose | Owner Contact |
|:---|:---|:---:|:---|:---|
| `appraiso-deployer@...` | `run.admin`<br>`storage.admin`<br>`serviceusage.serviceUsageAdmin` | `SYSTEM_MANAGED` | GitHub Actions automated container & asset deployment | `preeti.boddeti@msxint.com` |
| `appraiso-backend-dev@...` | `secretmanager.secretAccessor`<br>`cloudsql.client` | `SYSTEM_MANAGED` | Cloud Run backend microservices connecting to DB | `lead.architect@appraiso.com` |
| `employee-bq-mcp@...` | `bigquery.dataViewer`<br>`bigquery.jobUser` | `SYSTEM_MANAGED` | MCP server querying employee analytics datasets | `data.lead@appraiso.com` |
| `vertex-express@...` | `aiplatform.expressUser` | `SYSTEM_MANAGED` | GenAI pipeline endpoint inference | `mlops@appraiso.com` |
| `854814512954-compute@...` | `editor`<br>`aiplatform.user` | `SYSTEM_MANAGED` | GCP default runtime (decoupled from production) | `secops@appraiso.com` |

---

## 3. Directory File Map

| File | Purpose |
|:---|:---|
| [START_HERE.md](./START_HERE.md) | Beginner-friendly cheat sheet and quickstart guide |
| [CIS_5.5_SERVICE_ACCOUNT_POLICY.md](./CIS_5.5_SERVICE_ACCOUNT_POLICY.md) | Approved enterprise service account governance policy |
| [CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv](./CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv) | Master machine identity inventory |
| [CIS_5.5_SERVICE_ACCOUNT_EVIDENCE.csv](./CIS_5.5_SERVICE_ACCOUNT_EVIDENCE.csv) | Control findings and compliance evidence |
| [SERVICE_ACCOUNT_AUDIT_REPORT_2026-11-05.txt](./SERVICE_ACCOUNT_AUDIT_REPORT_2026-11-05.txt) | Formal auditor sign-off report |
| [scripts/collect_and_audit_service_accounts.ps1](./scripts/collect_and_audit_service_accounts.ps1) | 1-Click PowerShell auditor |
| [scripts/collect_and_audit_service_accounts.py](./scripts/collect_and_audit_service_accounts.py) | Python live GCP API collector & engine |
