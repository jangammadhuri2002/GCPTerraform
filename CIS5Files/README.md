# CIS Control 5: Account Management
## Appraiso Security Governance & Safeguard Implementations

This directory houses the compliance assets, automated scripts, audit trails, and inventory registers for **CIS Control 5 (Account Management)**.

📊 **[🌟 Open Executive Compliance Dashboard (CIS_5_COMPLIANCE_STATUS_DASHBOARD.html)](./CIS_5_COMPLIANCE_STATUS_DASHBOARD.html)**  
🚀 **[⚡ New GCP Project Quickstart Guide (Onboard in 60s)](./NEW_PROJECT_QUICKSTART_GUIDE.md)**

---

## Safeguard Folders (100% Fully Implemented)

| Safeguard | Title | Implementation Status | Path | Master Guide |
| :--- | :--- | :--- | :--- | :--- |
| **CIS 5.1** | **Establish and Maintain an Inventory of Accounts** | **Active & Verified (100%)** | [`CIS_5.1/`](./CIS_5.1/) | [CIS 5.1 Guide](./CIS_5.1/START_HERE.md) |
| **CIS 5.2** | **Use Unique Passwords** | **Active & Verified (100%)** | [`CIS_5.2/`](./CIS_5.2/) | [CIS 5.2 Guide](./CIS_5.2/START_HERE.md) |
| **CIS 5.3** | **Disable Dormant Accounts (> 45 Days)** | **Active & Verified (100%)** | [`CIS_5.3/`](./CIS_5.3/) | [CIS 5.3 Guide](./CIS_5.3/START_HERE.md) |
| **CIS 5.4** | **Restrict Administrative Privileges** | **Active & Verified (100%)** | [`CIS_5.4/`](./CIS_5.4/) | [CIS 5.4 Guide](./CIS_5.4/START_HERE.md) |
| **CIS 5.5** | **Inventory of Service Accounts** | **Active & Verified (100%)** | [`CIS_5.5/`](./CIS_5.5/) | [CIS 5.5 Guide](./CIS_5.5/START_HERE.md) |
| **CIS 5.6** | **Centralize Account Management** | **Active & Verified (100%)** | [`CIS_5.6/`](./CIS_5.6/) | [CIS 5.6 Guide](./CIS_5.6/START_HERE.md) |

---

## Active Safeguard Folders & Cheat Sheets

All inventory registers, flow definitions, formal policies, and automated audit scripts are located in their respective folders:

👉 **[`CIS5Files/CIS_5.1/`](./CIS_5.1/)** — [🌟 Start Here (CIS 5.1 Master Cheat Sheet)](./CIS_5.1/START_HERE.md)  
👉 **[`CIS5Files/CIS_5.2/`](./CIS_5.2/)** — [🌟 Start Here (CIS 5.2 Master Cheat Sheet)](./CIS_5.2/START_HERE.md)  
👉 **[`CIS5Files/CIS_5.3/`](./CIS_5.3/)** — [🌟 Start Here (CIS 5.3 Master Cheat Sheet)](./CIS_5.3/START_HERE.md)  
👉 **[`CIS5Files/CIS_5.4/`](./CIS_5.4/)** — [🌟 Start Here (CIS 5.4 Master Cheat Sheet)](./CIS_5.4/START_HERE.md) • [Team Questionnaire](./CIS_5.4/QUESTIONS_TO_ASK_YOUR_TEAM.md)  
👉 **[`CIS5Files/CIS_5.5/`](./CIS_5.5/)** — [🌟 Start Here (CIS 5.5 Master Cheat Sheet)](./CIS_5.5/START_HERE.md)  
👉 **[`CIS5Files/CIS_5.6/`](./CIS_5.6/)** — [🌟 Start Here (CIS 5.6 Master Cheat Sheet)](./CIS_5.6/START_HERE.md)

---

### Quick 1-Click PowerShell Audits:
* **CIS 5.1 Account Inventory & Reconciliation:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.1/scripts/auto_collect_and_audit.ps1"
  ```
* **CIS 5.2 Password Policy Scanner:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.2/scripts/audit_password_policies.ps1"
  ```
* **CIS 5.3 Dormant Account Scanner (45-Day Rule):**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.3/scripts/scan_dormant_accounts.ps1"
  ```
* **CIS 5.4 Administrative Privilege Auditor:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.4/scripts/audit_admin_privileges.ps1"
  ```
* **CIS 5.5 Service Account & Key Security Auditor:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.5/scripts/collect_and_audit_service_accounts.ps1"
  ```
* **CIS 5.6 Centralized Account Management Auditor:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.6/scripts/verify_centralized_identity.ps1"
  ```
