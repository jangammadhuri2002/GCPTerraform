# Appraiso — CIS Control 5 (Account Management: 5.1 – 5.6)
## MSXI Alignment, Implementation Summary & Approval Document

---

### Welcome & Purpose of This Document

We have prepared this document to walk you through **CIS Control 5 (Account Management — Safeguards 5.1 to 5.6)** for the **Appraiso** platform. Here, we explain **what we are achieving**, **what we are doing** across every identity layer, and **where your consent and approval are required**.

Wherever you see a **🔴 [MSXI ACTION / APPROVAL REQUIRED]** mark, we need your team's confirmation, decision, or input. Please review those highlighted items and share your feedback so we can finalize the right solution together.

---

## Quick Overview: How We Handle Each Identity Layer Across CIS 5

| Identity Layer | What Lives Here | How We Protect It | Current Status / Alternative |
| :--- | :--- | :--- | :--- |
| **1. MSXI Corporate & Auditor Users** | MSXI staff, auditors, and admins | Centralized SSO via **Microsoft Entra ID** with MSXI MFA | • Managed by **MSXI Corporate IT** (Appraiso relies on Entra ID tokens + quarterly user sync) |
| **2. Dealer & App Users** | Dealership users & inspectors | **Google Identity Platform / Firebase** with Password + TOTP MFA | • Password policy & MFA enforced; quarterly inventory reconciliation |
| **3. GCP Engineers & Admins** | Cloud/DevOps, DBAs, Security Auditors | Granular least-privilege IAM roles in `infra/iam_baseline.tf` (no `Owner`/`Editor` for daily work) | • Ready in Terraform; waiting on real corporate email lists |
| **4. Service Accounts (Non-Human)** | Backend runtime & CI/CD deployers | Dedicated per-environment SAs (`appraiso-backend`, `sa-cicd-deployer`) + **Workload Identity Federation (WIF)** | • **Zero JSON key files** allowed (`disableServiceAccountKeyCreation`) |
| **5. Cloud SQL Users** | Database runtime & admin logins | Private IP only, credentials in Secret Manager, least-privilege DB roles | • Inventory & audit scripts ready |

---

## Step-by-Step Breakdown: CIS 5.1 to 5.6

### CIS 5.1 — Establish and Maintain an Inventory of Accounts
* **What we are doing:** Keeping a single, up-to-date list of every human and system account that can access Appraiso (Entra ID, Identity Platform/Firebase, GCP IAM, and Cloud SQL) and running quarterly reviews to remove anyone who left.
* **How we are achieving it:** We built automated reconciliation scripts (`sync_msxi_api_and_reconcile.py`, `process_entra_and_reconcile.py`, `auto_collect_and_audit.ps1`) and the Master Account Inventory (`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`).

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 5.1]**
> * **Provide Live Entra ID User Feed:** Our quarterly reconciliation script currently uses a sample file (`sample_msxi_api_response.json`). Please share the **Entra ID `[username, mail]` API endpoint URL or a quarterly JSON/CSV export** (`msxi_users.json`) so we can reconcile against real MSXI users.
> * **Replace Sample Users:** Confirm the real list of active Appraiso/MSXI users so we can replace placeholder names in the inventory.

---

### CIS 5.2 — Use Unique Passwords
* **What we are doing:** Ensuring every account uses strong, unique passwords and Multi-Factor Authentication (MFA).
* **How we are achieving it:** Documented password and MFA standards in `CIS_5.2_PASSWORD_POLICY_SPECIFICATION.md` and built `audit_password_policies` scripts for Google Cloud Identity and Firebase/Identity Platform.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 5.2]**
> * **Entra ID Confirmation:** Since Microsoft Entra ID is owned by MSXI Corporate IT, please confirm that MSXI's corporate password + MFA policy is enforced for all Appraiso staff/auditors.
> * **Google Cloud Identity / Firebase Admin Access:** Our audit currently shows `Pending Admin Access` for Google Cloud Identity / Identity Platform. Please confirm who can verify these settings or grant read-only audit access.

---

### CIS 5.3 — Disable Dormant Accounts
* **What we are doing:** Automatically finding and disabling any user account that has not logged in for **90 days or more**.
* **How we are achieving it:** Built automated 90-day dormancy scanning scripts (`scan_dormant_accounts`) and quarterly offboarding approval reports.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 5.3]**
> * **Approve 90-Day Dormancy Rule:** Please confirm that **90 days of inactivity** is the approved threshold for disabling dormant accounts (or let us know if MSXI requires a shorter/longer window).
> * **Approve Offboarding Sign-Off:** Provide a named **Security Officer / Approver** to sign off on quarterly dormant-account disablement reports.

---

### CIS 5.4 — Restrict Administrator Privileges to Dedicated Administrator Accounts
* **What we are doing:** Ensuring engineers and admins do not use overly broad `Owner` or `Editor` permissions for daily work, and that admin access is strictly controlled.
* **How we are achieving it:** In `infra/iam_baseline.tf`, we replaced `Owner`/`Editor` with granular least-privilege role bundles for **Cloud Engineers**, **DB Engineers**, **Firebase Admins**, **Security Auditors**, and **Designated Project Admins**.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 5.4]**
> * **Choose Console Access Model:** Please confirm which model Appraiso engineers will follow in NPD/QA/PROD:
>   * **Option A (Recommended):** Read-Only access in the GCP Console (`roles/viewer` + `roles/logging.viewer`), with all changes deployed strictly via **Terraform**.
>   * **Option B:** Dedicated separate admin accounts (e.g., `name.admin@msxi.com`) for console changes.
>   * **Option C:** Existing corporate email with granular least-privilege role bundles (`infra/iam_baseline.tf`).
> * **Restrict `roles/owner`:** Confirm that `roles/owner` is restricted to **1–2 break-glass / lead identities** only.
> * **Provide Real Member Emails:** Please provide the corporate user/group emails to populate `cloud_engineer_members`, `db_engineer_members`, `firebase_admin_members`, `security_auditor_members`, and `designated_project_admin_members` in `infra/variables.tf`.

---

### CIS 5.5 — Establish and Maintain an Inventory of Service Accounts
* **What we are doing:** Tracking every non-human/machine account (Service Accounts), limiting what each one can touch, and eliminating static JSON key files.
* **How we are achieving it:** Created dedicated per-environment Service Accounts (`appraiso-backend-${env}`, `sa-cicd-deployer-${env}`) and enforced **keyless Workload Identity Federation (WIF)** for GitHub Actions. Built `collect_and_audit_service_accounts` scripts.

> 🟢 **Best Practice Applied:** **Zero JSON Service Account key files** (`disableServiceAccountKeyCreation`) and keyless WIF authentication are enforced by default. **Is this fine with your team?**

---

### CIS 5.6 — Centralize Account Management
* **What we are doing:** Centralizing authentication and access control through corporate identity providers instead of scattered local accounts.
* **How we are achieving it:** MSXI staff and auditors authenticate via **Microsoft Entra ID SSO (with MFA)**, and dealership users authenticate via **Google Identity Platform (with TOTP MFA)**.

> 🔴 **[MSXI ACTION / APPROVAL REQUIRED — CIS 5.6]**
> * **Confirm Centralized SSO:** Confirm that all MSXI/internal Appraiso users will authenticate exclusively through MSXI's Microsoft Entra ID tenant.

---

## Detailed Summary Matrix (CIS 5.1 – 5.6)

| CIS | Safeguard | How We Achieve It | Default Strategy / Numbers | MSXI Consent / Action Needed |
| :---: | :--- | :--- | :--- | :--- |
| **5.1** | Account Inventory | Automated reconciliation scripts + Master CSV | Quarterly reconciliation across Entra, Firebase, GCP, SQL | 🔴 **Provide** live Entra ID export/API & real user list |
| **5.2** | Unique Passwords | Password & MFA policy + audit scripts | Strong passwords + MFA on Entra & Identity Platform | 🔴 **Confirm** Entra policy & provide Google Admin/Identity check |
| **5.3** | Dormant Accounts | Automated 90-day dormancy scanner | **90 days** inactivity -> flag & disable | 🔴 **Approve** 90-day rule & name Security Officer for sign-off |
| **5.4** | Admin Privileges | Granular IAM role bundles in `infra/iam_baseline.tf` | Zero `Owner`/`Editor` for daily devs; 1–2 break-glass `Owner` | 🔴 **Choose** access model (Option A/B/C) & **provide** member emails |
| **5.5** | Service Accounts | Per-env SAs + Keyless WIF + audit scripts | **0 JSON keys**; dedicated runtime & CI/CD SAs | 🟢 **Confirm** keyless WIF & zero-JSON-key policy is fine |
| **5.6** | Centralized Identity | Entra ID SSO (staff) + Identity Platform (dealers) | Centralized MFA & SSO | 🔴 **Confirm** Entra ID SSO scope for all internal users |

---

### Formal Sign-Off Block (For MSXI Completion)

| Role | Name & Email | Title | Date | Approval Status |
| :--- | :--- | :--- | :--- | :--- |
| **MSXI Identity / IAM Lead** | *[Please Fill In]* | *[Title]* | *[Date]* | *[Approved / Changes Requested]* |
| **MSXI InfoSec / Compliance** | *[Please Fill In]* | *[Title]* | *[Date]* | *[Approved / Changes Requested]* |
| **Appraiso Technical Lead** | Miracle / Appraiso Engineering | Lead Cloud Engineer | 2026-12-02 | Ready for MSXI Review |
