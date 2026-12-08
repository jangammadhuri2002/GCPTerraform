# CIS 5.1: Quarterly Access Review Standard Operating Procedure (SOP) & Audit Evidence

---

## 1. Overview & Objective

**CIS Safeguard 5.1 Mandate:**
> *"Validate that all active accounts are authorized, on a recurring schedule at a minimum quarterly, or more frequently."*

This document defines the recurring 90-day verification process for all accounts across:
1. **Flow 1:** Microsoft Entra ID (Federated to GCP Console & Application).
2. **Flow 2:** Google Cloud Identity Platform (GCIP) & Firebase Authentication.

---

## 2. The 4-Step Quarterly Review Execution Workflow

```
   ┌────────────────────────────────────────────────────────────────────────┐
   │                  QUARTERLY TIMELINE (Every 90 Days)                    │
   ├────────────────────────────────────────────────────────────────────────┤
   │  Day 1: Snapshot Freeze                                                │
   │  • Pull fresh user lists from Entra ID and GCP Identity Platform.       │
   │  • Export to CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv.                     │
   ├────────────────────────────────────────────────────────────────────────┤
   │  Day 2 - 5: Automated & Manual Cross-Check                             │
   │  • Run reconcile script to catch ghost or disabled accounts.           │
   │  • Flag contractors whose Stop Date is within 30 days or expired.      │
   ├────────────────────────────────────────────────────────────────────────┤
   │  Day 6 - 15: Manager & Lead Review                                     │
   │  • Send filtered lists to Engineering Lead and Product/Ops Lead.       │
   │  • Leads confirm: Still with company? Role still appropriate?          │
   ├────────────────────────────────────────────────────────────────────────┤
   │  Day 16 - 20: Remediation & Audit Archival                             │
   │  • Revoke accounts marked for removal in Entra ID & Identity Platform.  │
   │  • Sign off the Quarterly Verification Certificate below.              │
   │  • Archive snapshot and sign-off in this directory.                    │
   └────────────────────────────────────────────────────────────────────────┘
```

### Automated Reconcile Command:
To run the automated reconciliation cross-check for Day 2-5:
```bash
python CIS5Files/CIS_5.1/scripts/run_quarterly_reconcile.py --entra "CIS5Files/CIS_5.1/entra_users.csv" --gcp "CIS5Files/CIS_5.1/gcp_users.txt"
```
*(Outputs: `FLAGGED_ACCOUNTS_ACTION_REQUIRED.csv` and `QUARTERLY_RECONCILIATION_REPORT_<DATE>.txt`)*

---

## 3. Reviewer Checklist & Action Steps

When reviewing each account, the reviewer must apply the following decision tree:

| Scenario Discovered | Required Action | Responsible Team | SLA |
| :--- | :--- | :--- | :--- |
| **Employee Resigned / Terminated** | Disable account in Entra ID; revoke GCP IAM bindings; disable user in Firebase/GCIP. | IT Admin / DevOps | Immediate (< 4 hours) |
| **Contractor Stop Date Passed** | Revoke access unless formal contract extension ticket is attached with new Stop Date. | Project Lead / IT | < 24 hours |
| **Department / Team Changed** | Remove old GCP IAM roles (e.g., revoke DB Admin if moved to Frontend). Assign least privilege. | Engineering Lead | < 48 hours |
| **Privileged Role Inactive > 45 Days** | Downgrade role from `Owner` or `Admin` to `Viewer` or remove until needed (CIS 5.3 alignment). | Cloud Security Lead | < 5 business days |
| **Unrecognized Account** | Immediately suspend account and trigger incident investigation. | SecOps Lead | Immediate |

---

## 4. Quarterly Remediation Action Log

Record any modifications or revocations made during the quarterly review:

| Date | Account Email | System / Flow | Action Taken | Reason | Approved By | Ticket Ref |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| *YYYY-MM-DD* | *user@appraiso.com* | *GCP Console / Flow 1* | *Revoked Editor role* | *Transferred to Product team* | *Head of Eng* | *TICK-1042* |
| *YYYY-MM-DD* | *vendor@partner.com* | *Firebase / Flow 2* | *Account Disabled* | *Contract finished 2024-09-30* | *Engineering Mgr* | *TICK-1055* |

---

## 5. Auditor Evidence Template: Quarterly Review Certificate

*(Complete and save a copy of this section every quarter for auditors)*

```markdown
================================================================================
                    CIS 5.1 QUARTERLY ACCOUNT AUTHORIZATION CERTIFICATE
================================================================================

Review Period:           [  ] Q1 (Jan-Mar)   [  ] Q2 (Apr-Jun)
                         [  ] Q3 (Jul-Sep)   [X] Q4 (Oct-Dec) - 2026

Date of Review:          2026-11-04
Review Scope:            • Flow 1: Microsoft Entra ID & Federated GCP Console Accounts
                         • Flow 2: Google Cloud Identity Platform & Firebase Auth Accounts

Reviewers:
• Engineering / Cloud:   [Name & Title, e.g., Head of Engineering]
• Operations / Product:  [Name & Title, e.g., Product Operations Lead]

Attestation Statement:
"I have reviewed the active accounts across Microsoft Entra ID, GCP IAM, and Firebase/GCIP 
as recorded in CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv. 
I confirm that:
1. Every active account corresponds to an active employee or authorized contractor.
2. The assigned privilege levels and roles reflect current legitimate business need.
3. All departed personnel and expired contractors have been deactivated.
4. Mandatory CIS 5.1 attributes (Name, Email, Dept, Start/Stop Date) are verified."

Sign-Off:
Reviewer Signature:      ________________________________________
Reviewer Name & Email:   ________________________________________
Date of Sign-Off:        ________________________________________

Audit Artifacts Attached:
[X] Snapshot of CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv
[X] Remediations recorded in Quarterly Remediation Action Log
================================================================================
```
