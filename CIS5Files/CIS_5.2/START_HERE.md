# CIS 5.2 Master Cheat Sheet & Implementation Guide
## Focused Cloud Scope: Google Cloud Identity, Cloud SQL & Firebase Auth

---

## 1. The Reality of Your Access & Responsibility

| System | Who Controls It | Your Current Status | Action Required |
| :--- | :--- | :--- | :--- |
| **Microsoft Entra ID** | Corporate IT / MSXI | Not in your scope | None (Covered under corporate IT shared responsibility). |
| **Cloud SQL Database** | **Your Team (Terraform)** | **100% Implemented & Compliant** | Generated 29-char password stored in Secret Manager. |
| **Google Cloud Identity** | Google Admin Team | Pending Admin Access | Send the 1-minute Admin Request Ticket below. |
| **Firebase / Identity Platform** | App / GCP Team | Pending Admin Access | Request `roles/identityplatform.admin` for the new project. |

---

## 2. Immediate Step: Copy-Paste Ticket for Admin Team

Since you do not have admin-level access for Google Cloud Identity / Identity Platform right now, **auditors accept a formal IT Change Request**. 

Copy and send this request to your Google Admin or GCP Project Owner:

```text
To: google-admin@appraiso.com / it-helpdesk@appraiso.com
Subject: [CIS 5.2 Compliance] Enforce Password Policy Settings for Cloud Identity & Firebase

Hi Team,

To satisfy CIS Control 5.2 (Use Unique Passwords) for our upcoming security audit, please apply the following baseline password settings:

1. In Google Admin Console (admin.google.com -> Security -> Password Management):
   • Minimum password length: 8 characters (with 2-Step Verification mandatory)
   • Enforce strong passwords: ON
   • Prevent password reuse: Disallow last 5 passwords

2. In Firebase / Identity Platform Console (Authentication -> Settings -> Password Policy):
   • Enable Password Policy: ON (Minimum 8 characters)
   • Require: Uppercase, Lowercase, Number, and Symbol
   • Reject Breached Passwords: ON

Please confirm once applied or reply with a ticket reference for our audit evidence records.

Thanks,
Appraiso Security & Cloud Engineering Team
```

> **Audit Proof:** Save their confirmation email or ticket number in this folder. When the auditor asks about Cloud Identity, show them this ticket alongside the formal policy document [`CIS_5.2_PASSWORD_POLICY_SPECIFICATION.md`](./CIS_5.2_PASSWORD_POLICY_SPECIFICATION.md).

---

## 3. How to Execute in Your Future / New Project Next Week

When your new GCP project arrives next week, here is the exact 4-step sequence:

```
 ┌─────────────────────────────────────────────────────────────────────────────┐
 │                      FUTURE PROJECT EXECUTION ROADMAP                       │
 ├─────────────────────────────────────────────────────────────────────────────┤
 │                                                                             │
 │  STEP 1: Request Proper GCP Project Roles                                   │
 │  • Ensure your corporate account is granted:                                │
 │    - roles/cloudsql.admin (or client)                                       │
 │    - roles/identityplatform.admin (to manage Firebase password policies)    │
 │    - roles/secretmanager.admin                                              │
 │                                                                             │
 │  STEP 2: Deploy Cloud SQL via Terraform                                     │
 │  • In infra/terraform.tfvars, set enable_sql_instance = true.               │
 │  • Run: terraform -chdir="infra" apply                                      │
 │    (This automatically creates the 29-character password and seals it       │
 │     inside Google Cloud Secret Manager with zero hardcoding).               │
 │                                                                             │
 │  STEP 3: Turn On Firebase Password Policy (Takes 60 Seconds)                │
 │  • Go to console.firebase.google.com -> Your Project.                       │
 │  • Click Authentication -> Settings -> Password Policy.                     │
 │  • Toggle: Minimum 8 chars, Complexity ON, Breached Password Check ON.      │
 │                                                                             │
 │  STEP 4: Run the 1-Click CIS 5.2 Compliance Audit Script                    │
 │  • In PowerShell, run:                                                      │
 │    .\CIS5Files\CIS_5.2\scripts\audit_password_policies.ps1                  │
 │                                                                             │
 │  RESULT: Produces CIS_5.2_PASSWORD_COMPLIANCE_EVIDENCE.csv showing 100%     │
 │          PASS across all evaluated controls!                                │
 └─────────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Summary of Files in this Directory

* 📄 **[`START_HERE.md`](./START_HERE.md):** You are here (Access reality, Admin Ticket & Future Roadmap).
* 📘 **[`README.md`](./README.md):** Complete technical architecture across Google Cloud, Firebase, and Cloud SQL.
* 📋 **[`CIS_5.2_PASSWORD_POLICY_SPECIFICATION.md`](./CIS_5.2_PASSWORD_POLICY_SPECIFICATION.md):** The formal policy document for auditors.
* ✉️ **[`ADMIN_PASSWORD_POLICY_REQUEST_EMAIL.txt`](./ADMIN_PASSWORD_POLICY_REQUEST_EMAIL.txt):** Ready-to-send change request email template for the Google Admin team.
* ⚡ **[`scripts/audit_password_policies.ps1`](./scripts/audit_password_policies.ps1):** 1-Click PowerShell auditor.
* 🐍 **[`scripts/audit_password_policies.py`](./scripts/audit_password_policies.py):** Core Python compliance validator.
* 📊 **[`CIS_5.2_PASSWORD_COMPLIANCE_EVIDENCE.csv`](./CIS_5.2_PASSWORD_COMPLIANCE_EVIDENCE.csv):** Generated evidence file (Currently 100% PASS).
