# CIS 5.1 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Inputs, Outputs, Scripts, and New Project Roadmap

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Control 5.1**, an auditor wants two simple things:
1. **An accurate list of everyone with access** to your systems (Name, Email, Department, Start Date).
2. **Proof that every 90 days (quarterly)**, a manager checks the list and removes anyone who left.

In your environment, you have accounts in **4 places**:
* **Microsoft Entra ID:** Corporate users (provided by the MSXI team API).
* **GCP IAM:** Cloud engineers and admins managing infrastructure.
* **Cloud SQL:** Database users and logins.
* **Google Cloud Identity & Firebase:** Mobile app admins and internal support staff.

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Script Does What?

| What We Are Doing | What is the INPUT? (Where it comes from) | Which SCRIPT handles it? | What is the OUTPUT? (What gets created) |
| :--- | :--- | :--- | :--- |
| **All-in-One Automated Pipeline (Easiest)** | Your GCP Project ID (fetches everything automatically) | ⚡ [`auto_collect_and_audit.ps1`](./scripts/auto_collect_and_audit.ps1) | • `CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`<br>• `PENDING_APPROVAL_OFFBOARDING.csv`<br>• `QUARTERLY_OFFBOARDING_APPROVAL_REPORT_*.txt` |
| **Flow 1: Corporate Entra ID (MSXI API)** | JSON file or live API `[username, mail]` from MSXI team | 🐍 [`sync_msxi_api_and_reconcile.py`](./scripts/sync_msxi_api_and_reconcile.py) | Updates Master Inventory & flags departed users who still have GCP or Cloud SQL access |
| **Flow 2: Cloud Identity & Firebase** | • `cloud_id_users.csv` (from Google Admin)<br>• `identity_platform_users.json` (from Firebase) | 🐍 [`manage_cloud_identity_users.py`](./scripts/manage_cloud_identity_users.py) | • `FLOW2_IDENTITY_PLATFORM_FIREBASE_INVENTORY.csv`<br>• Flags suspended & dormant accounts (> 45 days) |
| **Infra Setup for New Project** | `infra/terraform.tfvars` (list of user emails) | 🏗️ `infra/iam_baseline.tf` (Terraform) | Automatically configures least-privilege GCP roles, Firebase access & service accounts in GCP |
| **Sign-Off for Auditors** | Generated audit report from the script | 📋 [`QUARTERLY_REVIEW_SOP_AND_EVIDENCE.md`](./QUARTERLY_REVIEW_SOP_AND_EVIDENCE.md) | Signed certificate to show auditors proof of quarterly review |

---

## 3. What to Do When Your New Account / WIF Arrives Next Week

When you get access to your new GCP account or setup Workforce Identity Federation (WIF) next week, **follow these 3 simple steps**:

```
 ┌─────────────────────────────────────────────────────────────────────────────┐
 │                       YOUR 3-STEP ROADMAP NEXT WEEK                         │
 ├─────────────────────────────────────────────────────────────────────────────┤
 │                                                                             │
 │  STEP 1: Set Up Roles (Day 1)                                               │
 │  • Open infra/terraform.tfvars and paste your engineers' emails.            │
 │  • Run: terraform -chdir="infra" apply                                      │
 │    (This creates all least-privilege roles without using dangerous Owner)   │
 │                                                                             │
 │  STEP 2: Get MSXI User Data (Day 2)                                         │
 │  • Ask the MSXI team: "Please share the Entra ID user list [username, mail]│
 │    or the API endpoint URL."                                                │
 │  • Save it to CIS5Files/CIS_5.1/msxi_users.json                             │
 │                                                                             │
 │  STEP 3: Run the 1-Click Pipeline                                           │
 │  • In PowerShell, run ONE command:                                          │
 │    .\CIS5Files\CIS_5.1\scripts\auto_collect_and_audit.ps1 -ProjectId "YOUR_ID"│
 │                                                                             │
 │  RESULT: Your entire CIS 5.1 Master Inventory and Audit reports are         │
 │          generated automatically in 5 seconds!                              │
 └─────────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Understanding the Generated Files (Outputs)

After running the pipeline, you will see 3 key files:

1. 📊 **[`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`](./CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv):**
   * **What it is:** Your official inventory list.
   * **Who gets it:** Hand this directly to the CIS auditor. It contains 100% of the mandatory fields (Name, Email, Dept, Start Date, Role).

2. ⚠️ **[`PENDING_APPROVAL_OFFBOARDING.csv`](./PENDING_APPROVAL_OFFBOARDING.csv):**
   * **What it is:** A list of any users who were removed from Entra ID but still have access in GCP or Cloud SQL.
   * **What to do:** Use this to ask the DBA or Lead for approval to remove them.

3. 📄 **`QUARTERLY_OFFBOARDING_APPROVAL_REPORT_<DATE>.txt`:**
   * **What it is:** An audit trail report containing a ready-to-send email template to your Leads and DBAs.

---

## 5. Summary Cheat Sheet for Daily & Quarterly Use

* **Day-to-Day:** 
  You don't need to do anything manually.
* **Every 90 Days (Quarterly):**
  Run:
  ```powershell
  .\CIS5Files\CIS_5.1\scripts\auto_collect_and_audit.ps1 -ProjectId "YOUR_PROJECT_ID"
  ```
  Check `PENDING_APPROVAL_OFFBOARDING.csv`, revoke any approved leavers, and have your Lead sign the report. That's it!
