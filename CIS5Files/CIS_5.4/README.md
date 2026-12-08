# CIS Control 5: Account Management
## Safeguard 5.4: Restrict Administrator Privileges (Architecture & Technical Specification)

This folder contains the complete operational implementation for **CIS Safeguard 5.4** (*Restrict Administrator Privileges to Dedicated Administrator Accounts*).

---

## 1. Control Mandate & Security Context

> *"Restrict administrator privileges to dedicated administrator accounts on enterprise assets. Conduct general computing activities, such as internet browsing, email, and productivity suite use, from the user's primary, non-privileged account."*

### Why Primitive Roles (`roles/owner` and `roles/editor`) Are Prohibited:
* In Google Cloud, primitive roles grant broad, unmonitored permissions across every present and future service.
* If an account with `roles/owner` is compromised via email phishing or web session hijacking, the adversary gains the ability to:
  1. Delete production databases and backups.
  2. Modify firewall rules to open private networks to `0.0.0.0/0`.
  3. Exfiltrate customer data without triggering service-specific audit alerts.

---

## 2. Appraiso's Confirmed Architecture: Designated Admin Gatekeeper Model

Appraiso has implemented the **Designated Admin Gatekeeper Strategy**, separating high-privilege administrative ownership from everyday computing activities:

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                   DESIGNATED ADMIN & ROLE REQUEST GATEKEEPER MODEL                     │
├────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                        │
│   [ Workforce Engineer ]             [ Designated Admin ]         [ Target GCP Project ]│
│   (preeti.boddeti@msxint.com)        (admin.appraiso@msxint.com)   (newaiproject-510015) │
│            │                                    │                           │          │
│            │ 1. Submits Role Request            │                           │          │
│            ├───────────────────────────────────>│                           │          │
│            │                                    │                           │          │
│            │                                    │ 2. Evaluates Justification│          │
│            │                                    │    & checks Least-Privilege          │
│            │                                    │                           │          │
│            │                                    │ 3. Updates Terraform      │          │
│            │                                    │    (infra/iam_baseline.tf)│          │
│            │                                    ├──────────────────────────>│          │
│            │                                    │                           │          │
│            │ 4. Accesses with Least-Privilege   │                           │          │
│            └───────────────────────────────────────────────────────────────>│          │
│                                                                                        │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

### Key Pillars of the Strategy:
1. **Primary Workforce Account (`preeti.boddeti@msxint.com`):**
   * Used for daily work: email, coding, pull requests, reviewing dashboards.
   * Has **zero administrative or Owner roles**. If an email phishing attack targets this account, the cloud remains completely safe.
2. **Dedicated Project Administrator (`admin.appraiso@msxint.com`):**
   * Bound to `roles/resourcemanager.projectIamAdmin` and project management in `infra/iam_baseline.tf`.
   * Acts as the single gatekeeper for role assignments.
   * Strictly prohibited from general email reading or web browsing.
3. **Controlled Role Assignment:**
   * Engineers from different teams (DBAs, DevOps, Firebase, Data) request roles from the Designated Admin.
   * Roles are provisioned through Terraform (`infra/iam_baseline.tf`) and peer-reviewed in Git.

---

## 3. Pre-Configured Assets in this Repository

1. **Designated Admin & Least-Privilege Terraform Baseline:**
   * [`infra/iam_baseline.tf`](../../infra/iam_baseline.tf) defines exact least-privilege role mappings and binds `var.designated_project_admin_members` as the sole role-assignment authority.
2. **Dedicated CI/CD Service Account:**
   * `sa-cicd-deployer-${var.environment}` configured with `roles/run.developer` and `roles/artifactregistry.writer` (scoped strictly to automated pipeline deployment).
3. **Audit Scanner:**
   * [`scripts/audit_admin_privileges.py`](./scripts/audit_admin_privileges.py) & [`.ps1`](./scripts/audit_admin_privileges.ps1) validate that no primitive `Owner` or `Editor` roles are assigned to workforce members.
