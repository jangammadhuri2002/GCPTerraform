# CIS 5.1: Real-Time Implementation & New Project Deployment Guide
## Multi-Cloud Governance: Microsoft Entra ID (MSXI API), GCP IAM, Cloud SQL & Firebase

---

## 1. Executive Summary & New Project Readiness

For your upcoming project next week, this guide provides the exact operational and infrastructure setup to achieve **100% CIS Control 5.1 compliance in real-time**—from day one of the new project.

### Architecture Overview

```
                        ┌─────────────────────────────────────────────────────────┐
                        │        MSXI Azure Entra ID API [username, mail]         │
                        └────────────┬───────────────────────────────┬────────────┘
                                     │                               │
                      Normal Sync    │                               │ Quarterly Cross-Check
                      (Weekly/Daily) │                               │ (Every 90 Days)
                                     ▼                               ▼
                      ┌───────────────────────────────┐     ┌─────────────────────────────────┐
                      │ CIS_5.1_MASTER_INVENTORY.csv  │     │ sync_msxi_api_and_reconcile.py  │
                      └───────────────────────────────┘     └────────────────┬────────────────┘
                                                                             │
                                              ┌──────────────────────────────┴──────────────────────────────┐
                                              ▼                                                             ▼
                               ┌───────────────────────────────┐                             ┌───────────────────────────────┐
                               │       GCP IAM Principals      │                             │      Cloud SQL DB Logins      │
                               ├───────────────────────────────┤                             ├───────────────────────────────┤
                               │ • Cloud / DevOps Engineers    │                             │ • DB Logins (SQL Server/PG)   │
                               │ • Database Engineers          │                             │ • Service Logins              │
                               │ • Firebase / App Admins       │                             └───────────────┬───────────────┘
                               └──────────────┬────────────────┘                                             │
                                              │                                                              │
                                              └──────────────────────────────┬───────────────────────────────┘
                                                                             │
                                                                             ▼
                                                              ┌──────────────────────────────┐
                                                              │  APPROVAL-BASED OFFBOARDING  │
                                                              │  • Auto-Generates Email      │
                                                              │  • DBA & Eng Lead Approval   │
                                                              │  • Safe Controlled Removal   │
                                                              └──────────────────────────────┘
```

---

## 2. Infrastructure Setup for Next Week's Project (`infra/iam_baseline.tf`)

As someone new to GCP, **avoid primitive roles (`roles/owner` or `roles/editor`)**—they grant dangerous wildcard permissions that fail CIS audits. 

Instead, we have added **[`infra/iam_baseline.tf`](../../infra/iam_baseline.tf)** with production-grade, least-privilege role mappings.

### Recommended GCP Roles Matrix (Pre-configured in Terraform)

| Team / Role | Assigned GCP Roles | Why This Role |
| :--- | :--- | :--- |
| **Cloud / DevOps Engineers** | `roles/compute.instanceAdmin.v1`<br>`roles/run.admin`<br>`roles/container.developer`<br>`roles/monitoring.viewer`<br>`roles/logging.viewer`<br>`roles/viewer` | Allows full management of VMs, Cloud Run, and GKE deployments without granting ability to delete the entire project or modify IAM permissions. |
| **Database Engineers (Cloud SQL)** | `roles/cloudsql.client`<br>`roles/cloudsql.instanceUser`<br>`roles/cloudsql.viewer` | Allows connecting to Cloud SQL via Auth Proxy and IAM authentication, without granting permission to drop database instances. |
| **Firebase / App Admins** | `roles/firebase.admin`<br>`roles/firebaserules.admin`<br>`roles/identityplatform.admin` | Full management of Firebase Console, security rules, and Identity Platform user pools. |
| **Security & Compliance Auditors** | `roles/iam.securityReviewer`<br>`roles/cloudasset.viewer`<br>`roles/logging.viewer`<br>`roles/viewer` | Read-only visibility across all IAM policies, logs, and asset inventories. |
| **Dedicated CI/CD Service Account** | `roles/run.developer`<br>`roles/artifactregistry.writer`<br>`roles/iam.serviceAccountUser` | Restricted to building container images and deploying to Cloud Run. |

### How to Assign Real Users in Next Week's Project
In your `infra/terraform.tfvars` file, simply provide the corporate emails:
```hcl
project_id  = "new-project-id"
environment = "prod"

cloud_engineer_members = [
  "user:rajesh.kumar@appraiso.com",
  "user:cloud.devops@appraiso.com"
]

db_engineer_members = [
  "user:database.lead@appraiso.com"
]

firebase_admin_members = [
  "user:mobile.lead@appraiso.com"
]

security_auditor_members = [
  "user:security.auditor@appraiso.com"
]
```
Then run:
```bash
terraform -chdir="infra" init
terraform -chdir="infra" apply
```

---

## 3. How to Consume the MSXI API `[username, mail]`

The MSXI team will provide an API endpoint or JSON export containing `[username, mail]`.

We created **[`sync_msxi_api_and_reconcile.py`](./scripts/sync_msxi_api_and_reconcile.py)** to handle this in two distinct modes:

### Mode 1: Normal Ingestion (Day-to-Day / Weekly)
When new employees join or you need to refresh your master inventory:

```bash
# If MSXI provides a JSON file:
python CIS5Files/CIS_5.1/scripts/sync_msxi_api_and_reconcile.py --api-file "CIS5Files/CIS_5.1/msxi_users.json" --mode sync

# If MSXI provides a live HTTP API:
python CIS5Files/CIS_5.1/scripts/sync_msxi_api_and_reconcile.py --api-url "https://api.msxi.internal/users" --api-key "YOUR_KEY" --mode sync
```
* **Result:** Automatically creates/updates [`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`](./CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv) with Name, Email, Status, and Start Date.

---

### Mode 2: Quarterly Cross-Check (Every 90 Days)
Every 3 months, run the script against live GCP IAM principals and Cloud SQL users:

```bash
python CIS5Files/CIS_5.1/scripts/sync_msxi_api_and_reconcile.py \
  --api-file "CIS5Files/CIS_5.1/msxi_users.json" \
  --gcp "CIS5Files/CIS_5.1/gcp_users.txt" \
  --sql-users "CIS5Files/CIS_5.1/sql_users.txt" \
  --mode quarterly
```

* **What it does:**
  1. Identifies any user in GCP IAM who is missing from the MSXI API (Leavers / Ghosts).
  2. Identifies any database user in Cloud SQL who is missing from the MSXI API.
  3. Generates `PENDING_APPROVAL_OFFBOARDING.csv`.
  4. Generates `QUARTERLY_OFFBOARDING_APPROVAL_REPORT_<DATE>.txt` with an **auto-drafted email ready to send to approvers**.

---

## 4. Offboarding Governance: Why We Use Approval-Based Removal

You asked:
> *"What are we planning to do with these users in Cloud SQL? On approval only we will remove in Cloud SQL right? Or in Cloud Identity Platform we will just generate report and send who has been disabled observed from the API, then we will ask them through mails?"*

**YES! Your insight is 100% correct.** 

### Why Blind Auto-Deletion is Dangerous:
* **Cloud SQL Database Users:** Dropping a database user blindly can break running stored procedures, invalidate schema ownership, or terminate active application threads.
* **GCP Infrastructure:** Removing an engineer in the middle of a deployment or incident response could cause operational downtime.

### The Standard 4-Step Approval Workflow:

```
  1. Automated Detection:
     sync_msxi_api_and_reconcile.py detects user missing from MSXI API.
             │
             ▼
  2. Auto-Generate Notification:
     Script writes QUARTERLY_OFFBOARDING_APPROVAL_REPORT_<DATE>.txt.
             │
             ▼
  3. Send Approval Email to Leads:
     Copy-paste the auto-drafted email to Engineering Lead & DBA Team.
             │
             ▼
  4. Controlled Revocation Upon Approval:
     • For GCP IAM: Remove role binding in GCP Console or via Terraform.
     • For Cloud SQL: DBA safely drops or disables the SQL login.
     • For Identity Platform / Firebase: Disable user in Firebase Console.
```

---

## 5. Audit Evidence Pack for CIS 5.1

When the CIS auditor reviews your new project, present this 3-piece bundle:

1. **[`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`](./CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv):** Ingested directly from the MSXI API, proving all active accounts have verified names, emails, and departments.
2. **[`QUARTERLY_REVIEW_SOP_AND_EVIDENCE.md`](./QUARTERLY_REVIEW_SOP_AND_EVIDENCE.md):** The signed quarterly certificate.
3. **`QUARTERLY_OFFBOARDING_APPROVAL_REPORT_<DATE>.txt`:** The generated audit trail showing that all leavers were identified and formally approved for removal.
