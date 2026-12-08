# CIS 5.3 Master Cheat Sheet & Quickstart Guide
## Safeguard 5.3: Disable Dormant Accounts (45-Day Inactivity Rule)

---

## 1. What CIS 5.3 Says in 30 Seconds

**The Official CIS Requirement:**
> *"Delete or disable any dormant accounts after a period of 45 days of inactivity, where supported."*

* **The Rule:** If an account has not logged in for **45 consecutive days**, it must be **disabled or suspended**.
* **Why:** Unused accounts are prime targets for attackers. Closing idle accounts closes potential backdoors.
* **Audit Standard:** An auditor checks if any account marked "Active" has a last login older than 45 days. If **0 users** exceed 45 days while active $\rightarrow$ **100% PASS!**

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Script Does What?

| Task | What is the INPUT? | Which SCRIPT Handles It? | What is the OUTPUT? (What Gets Created) |
| :--- | :--- | :--- | :--- |
| **Automated 45-Day Dormancy Audit** | Existing 5.1 Master Inventory (`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`) | ⚡ [`scan_dormant_accounts.ps1`](./scripts/scan_dormant_accounts.ps1) | • `CIS_5.3_DORMANCY_COMPLIANCE_EVIDENCE.csv`<br>• `DORMANT_ACCOUNTS_AUDIT_REPORT_*.txt`<br>• `ACTION_REQUIRED_DORMANT_USERS.csv` |
| **Formal Policy for Auditors** | Approved Corporate Standard | 📋 [`CIS_5.3_DORMANT_ACCOUNT_POLICY.md`](./CIS_5.3_DORMANT_ACCOUNT_POLICY.md) | Official policy document proving governance to CIS auditors |
| **Authorized Exemptions** | Emergency break-glass accounts | Included in Policy & Audit Report | Documents why emergency accounts don't log in regularly |

---

## 3. The 1-Click Execution Command

You don't need to do any manual math. Run this **one command** in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.3/scripts/scan_dormant_accounts.ps1"
```

### What It Does (In 1 Second):
1. Reads all accounts from your master inventory.
2. Calculates: `Days Inactive = Today's Date - Last Login Date`.
3. Checks if any user inactive $> 45$ days is still marked "Active".
4. Generates your official auditor report and action list!

---

## 4. What to Do When Your New Project Arrives Next Week

```
 ┌─────────────────────────────────────────────────────────────────────────────┐
 │                      YOUR 3-STEP ROADMAP NEXT WEEK                          │
 ├─────────────────────────────────────────────────────────────────────────────┤
 │                                                                             │
 │  STEP 1: Run Your CIS 5.1 Inventory                                         │
 │  • Run the 5.1 pipeline to capture all users and their last login dates.    │
 │                                                                             │
 │  STEP 2: Run the CIS 5.3 Dormancy Scanner                                   │
 │  • Run: .\CIS5Files\CIS_5.3\scripts\scan_dormant_accounts.ps1               │
 │                                                                             │
 │  STEP 3: Check ACTION_REQUIRED_DORMANT_USERS.csv                            │
 │  • If any user is flagged as Active but inactive > 45 days:                 │
 │    - In Google Admin: Change status to "Suspended".                         │
 │    - In Firebase Console: Toggle user to "Disabled".                        │
 │                                                                             │
 │  RESULT: Your dormancy evidence is 100% compliant for the auditor!          │
 └─────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Summary of Files in this Directory

* 📄 **[`START_HERE.md`](./START_HERE.md):** You are here (Quickstart & Cheat Sheet).
* 📘 **[`README.md`](./README.md):** Complete technical architecture & 45-day calculation logic.
* 📋 **[`CIS_5.3_DORMANT_ACCOUNT_POLICY.md`](./CIS_5.3_DORMANT_ACCOUNT_POLICY.md):** Formal policy document for auditors.
* ⚡ **[`scripts/scan_dormant_accounts.ps1`](./scripts/scan_dormant_accounts.ps1):** 1-Click PowerShell runner.
* 🐍 **[`scripts/scan_dormant_accounts.py`](./scripts/scan_dormant_accounts.py):** Core Python dormancy calculation engine.
