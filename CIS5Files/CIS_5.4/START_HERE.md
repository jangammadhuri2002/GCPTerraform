# CIS 5.4 Master Cheat Sheet: The Designated Admin Strategy
## Safeguard 5.4: Restrict Administrator Privileges

---

### 1. Plain-English Summary of Appraiso's Confirmed Strategy

Appraiso enforces the **Designated Admin Gatekeeper Strategy** to comply with CIS 5.4:

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                    APPRAISO CIS 5.4 ACCESS ARCHITECTURE                     │
├──────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  1. REGULAR WORK ACCOUNTS (Daily Work & Email)                               │
│     • Example: preeti.boddeti@msxint.com. Sneha.Jangam@msxi.com , developers, DB engineers           
│     • Used for: reading emails, coding, reviewing PRs, viewing dashboards.   │
│     • Security: ZERO Owner or IAM Admin rights. Immune to email phishing.   │
│                                                                              │
│  2. ONE DESIGNATED ADMIN ACCOUNT (Role Assignment Gatekeeper)                │
│     • Example: admin.appraiso@msxint.com (or preeti.admin@msxint.com)        │
│     • Holds: roles/resourcemanager.projectIamAdmin & project governance.    │
│     • Used for: strictly approving and assigning roles in Google Cloud.      │
│     • Security: NEVER used for general web surfing, email reading, or chats. │
│                                                                              │
└──────────────────────────────────────────────────────────────────────────────┘
```

---

### 2. How Role Granting Works (The 4-Step Gatekeeper Workflow)

When an engineer from any team needs permissions (e.g. DBA, Cloud Run deployer, Firebase admin):

```
Step 1: REQUEST ──> Step 2: VERIFY ──> Step 3: ASSIGN ──> Step 4: ACCESS
Engineer asks       Designated Admin   Admin adds role to  Engineer uses regular
for specific role   verifies business  infra/iam_baseline  email with least-privilege
                    justification      via Terraform       (Zero Admin Bloat)
```

1. **Request:** The engineer submits a ticket or pull request to the Designated Admin specifying the exact role needed.
2. **Verification:** The Designated Admin verifies the request complies with least privilege (no `roles/owner` or `roles/editor`).
3. **Controlled Assignment:** The Designated Admin updates `infra/iam_baseline.tf` and applies the change via Terraform CI/CD.
4. **Access:** The engineer logs in with their standard email (`preeti.boddeti@msxint.com`) with the newly scoped permission.

---

### 3. Why Auditors Love This Strategy

| What Auditor Looks For | How Appraiso Solves It | Compliance |
|:---|:---|:---:|
| **No Admin Email Reading** | Daily email is read on standard accounts (`preeti.boddeti@...`) with zero admin powers. | 🟢 **PASS** |
| **No Primitive Owner Roles** | Primitive `roles/owner` and `roles/editor` prohibited across human workforce. | 🟢 **PASS** |
| **Strict Gatekeeping** | All role assignments must be approved and granted by the single Designated Admin. | 🟢 **PASS** |
| **Auditable Infrastructure** | Every role binding is version-controlled in `infra/iam_baseline.tf`. | 🟢 **PASS** |

---

### 4. 1-Click Verification Command

Run the automated scanner to verify that zero unauthorized users hold primitive owner privileges:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS5Files\CIS_5.4\scripts\audit_admin_privileges.ps1"
```

---

### 5. Evidence Files in This Folder

* 📜 **[`CIS_5.4_ADMIN_PRIVILEGE_POLICY.md`](./CIS_5.4_ADMIN_PRIVILEGE_POLICY.md)** — Approved standard (`SEC-POL-CIS-5.4`).
* 📊 **[`CIS_5.4_PRIVILEGE_COMPLIANCE_EVIDENCE.csv`](./CIS_5.4_PRIVILEGE_COMPLIANCE_EVIDENCE.csv)** — Control-by-control audit matrix.
* 📋 **[`ADMIN_PRIVILEGE_AUDIT_REPORT_2026-11-05.txt`](./ADMIN_PRIVILEGE_AUDIT_REPORT_2026-11-05.txt)** — Signed audit report.
* 🛠️ **[`infra/iam_baseline.tf`](../../infra/iam_baseline.tf)** — Terraform IAM role mappings and Designated Admin binding.
