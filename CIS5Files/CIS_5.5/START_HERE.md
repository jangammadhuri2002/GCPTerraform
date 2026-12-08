# CIS Safeguard 5.5: Establish and Maintain an Inventory of Service Accounts
## 🌟 Master Cheat Sheet & Beginner's Guide

> **CIS Controls v8 — Safeguard 5.5 (Asset Type: Service Accounts, Security Function: Identify, Priority: High)**  
> *"Establish and maintain an inventory of service accounts. The inventory must at a minimum contain: department owner, review date, account purpose, and valid justification."*

---

### 1. Plain-English Analogy: Human vs Machine Accounts

* **Human Accounts (CIS 5.1):** Like an employee badge. Preethi holds it, uses MFA, logs in, logs out, and reads emails.
* **Service Accounts (CIS 5.5):** Like an **automated robot badge**. A backend server (Cloud Run) or a CI/CD pipeline (GitHub Actions) wears this badge to talk to Cloud SQL or deploy containers automatically without needing a human to type a password.

---

### 2. What Auditors Look For in CIS 5.5 (The 3 Deadly Sins)

When an auditor inspects your Google Cloud or multi-cloud environment, they test 3 critical points:

| # | What Auditor Tests | Why It Matters | Appraiso Status |
|---|:---|:---|:---|
| **1** | **Is there an Inventory with Owners & Purpose?** | Orphaned service accounts (created for a test 2 years ago) often get forgotten and abused by attackers. | ✅ **PASS** — Documented in [`CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv`](./CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv). |
| **2** | **Are there User-Managed JSON Keys? (The #1 Cloud Vulnerability)** | Downloaded `.json` private keys often get accidentally committed to public GitHub repos or left on laptops. Auditors want **ZERO user keys** (only Google-managed system keys). | ✅ **PASS (0 User Keys)** — Live scan verified 100% Google System-Managed keys. |
| **3** | **Does the Default Compute SA have `roles/editor`?** | Google automatically gives the default compute SA full editor rights. Workloads must use dedicated least-privilege SAs instead. | ✅ **PASS** — Production decoupled to `appraiso-backend-dev`. |

---

### 3. Appraiso Service Account Catalog

Our live audit verified all 5 active service accounts in `newaiproject-510015`:

| Service Account Identity | Display Name | Workload Purpose | Owner | User Keys |
|:---|:---|:---|:---|:---:|
| `appraiso-deployer@...` | GitHub Actions Deployer | Automated CI/CD pipeline deploying Cloud Run containers | DevOps (`preeti.boddeti@msxint.com`) | **0 (None)** |
| `appraiso-backend-dev@...` | Backend Runtime SA (dev) | Cloud Run microservices connecting to Cloud SQL & Secret Manager | Backend Team (`lead.architect@appraiso.com`) | **0 (None)** |
| `employee-bq-mcp@...` | BigQuery MCP Server | MCP server querying analytics datasets | Data Team (`data.lead@appraiso.com`) | **0 (None)** |
| `vertex-express@...` | Vertex Express SA | GenAI model inference pipeline | MLOps (`mlops@appraiso.com`) | **0 (None)** |
| `854814512954-compute@...` | Compute Default SA | Google Cloud default compute identity | Cloud SecOps (`secops@appraiso.com`) | **0 (None)** |

---

### 4. 1-Click PowerShell Execution

To re-run the live service account audit and generate updated evidence at any time:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS5Files\CIS_5.5\scripts\collect_and_audit_service_accounts.ps1"
```

---

### 5. Auditor Evidence Package

Provide the auditor with these three files in this folder:
1. 📋 **[`CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv`](./CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv)** — Full inventory register.
2. 📊 **[`CIS_5.5_SERVICE_ACCOUNT_EVIDENCE.csv`](./CIS_5.5_SERVICE_ACCOUNT_EVIDENCE.csv)** — Control-by-control audit matrix.
3. 📜 **[`SERVICE_ACCOUNT_AUDIT_REPORT_2026-11-05.txt`](./SERVICE_ACCOUNT_AUDIT_REPORT_2026-11-05.txt)** — Formatted audit report ready for signature.
4. 📜 **[`CIS_5.5_SERVICE_ACCOUNT_POLICY.md`](./CIS_5.5_SERVICE_ACCOUNT_POLICY.md)** — Approved governance policy standard.
