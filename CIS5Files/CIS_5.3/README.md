# CIS Control 5: Account Management
## Safeguard 5.3: Disable Dormant Accounts (Technical Architecture & Verification Guide)

This folder contains the complete operational implementation for **CIS Safeguard 5.3** (*Disable Dormant Accounts*) across **Google Cloud Identity**, **Firebase Authentication**, **Cloud SQL**, and **Microsoft Entra ID**.

---

## 1. CIS Safeguard 5.3 Mandate & Assessment Specification

> *"Delete or disable any dormant accounts after a period of 45 days of inactivity, where supported."*

### Assessment Criteria (What the Auditor Evaluates):
1. **The 45-Day Threshold:** Does the organization monitor and enforce a maximum inactivity threshold of 45 days?
2. **Identification Mechanism:** Can the organization reliably determine the timestamp of the last interactive sign-in across all enterprise assets?
3. **Automated / Administrative Disablement:** Are dormant accounts transitioned to a non-functional state (`Suspended` or `Disabled`) to block authentication attempts?
4. **Exceptions Governance:** Are non-human accounts (service accounts) and emergency break-glass credentials properly classified and accounted for?

---

## 2. Inactivity Tracking Across Platforms

```
                                  ┌──────────────────────────────────────────────┐
                                  │      CIS 5.3 DORMANCY DETECTION ARCHITECTURE │
                                  └──────────────────────┬───────────────────────┘
                                                         │
         ┌───────────────────────────────────────────────┼───────────────────────────────────────────────┐
         ▼                                               ▼                                               ▼
┌─────────────────────────────────┐             ┌─────────────────────────────────┐             ┌─────────────────────────────────┐
│ 1. Google Cloud Identity        │             │ 2. Firebase / Identity Platform │             │ 3. Cloud SQL & Service Accounts │
├─────────────────────────────────┤             ├─────────────────────────────────┤             ├─────────────────────────────────┤
│ • Field: Last Sign In           │             │ • Field: lastLoginAt /          │             │ • Cloud SQL: Unused database    │
│ • Threshold: > 45 days          │             │   lastSignInTime                │             │   logins flagged by script      │
│ • Action: Admin sets status     │             │ • Threshold: > 45 days          │             │ • Service Accounts: Governed    │
│   from Active -> Suspended      │             │ • Action: User disabled = true  │             │   under CIS 5.5 (Key rotation)  │
└─────────────────────────────────┘             └─────────────────────────────────┘             └─────────────────────────────────┘
```

---

## 3. The 3 Lifecycle Buckets

Our scanner categorizes accounts into 3 operational states based on the calculation:
$$\text{Days Inactive} = \text{Current Date} - \text{Last Successful Sign-In Date}$$

| State | Inactivity Range | Operational Status | Required Action |
| :--- | :--- | :--- | :--- |
| 🟢 **Active / Healthy** | $0 \le \text{Days} \le 30$ | Compliant Active | No action required. User actively utilizing access. |
| 🟡 **Approaching Dormancy** | $31 \le \text{Days} \le 44$ | Warning State | Automated email notification to user: *"Your account will be suspended in $X$ days if unused."* |
| 🔴 **Dormant** | $\text{Days} \ge 45$ | **Non-Compliant if Active** | Account must be transitioned to **`Suspended`** or **`Disabled`**. |

---

## 4. Execution Scripts & Outputs

We built an automated dormancy engine:
👉 **[`scripts/scan_dormant_accounts.py`](./scripts/scan_dormant_accounts.py)**
👉 **[`scripts/scan_dormant_accounts.ps1`](./scripts/scan_dormant_accounts.ps1)**

### Running the Scan:
```powershell
powershell -ExecutionPolicy Bypass -File "CIS5Files/CIS_5.3/scripts/scan_dormant_accounts.ps1"
```

### Outputs Generated:
1. `CIS_5.3_DORMANCY_COMPLIANCE_EVIDENCE.csv`: Complete account-by-account breakdown with exact inactive days, status, and pass/fail evaluation.
2. `DORMANT_ACCOUNTS_AUDIT_REPORT_<DATE>.txt`: Formatted executive audit report with auditor sign-off block.
3. `ACTION_REQUIRED_DORMANT_USERS.csv`: Filtered action list of any accounts needing immediate suspension.
