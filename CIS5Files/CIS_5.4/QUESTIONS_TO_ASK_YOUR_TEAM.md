# CIS 5.4: Clarification Questions to Ask Your Team / Lead
## Use This Questionnaire in Your Team Meeting

When discussing how your team will manage access in next week's new project, ask these **3 specific questions** to clear up all doubts:

---

### Question 1: What type of access will our engineers have in the GCP Console?
* **Option A (The Gold Standard):** 
  *"Will engineers have **Read-Only access** in the GCP Console (`roles/viewer` + `roles/logging.viewer`), while all infrastructure deployments and changes are done strictly through **Terraform**?"*
  * 👉 **If YES:** This is the easiest, cleanest, and most secure path. You achieve instant 100% compliance with CIS 5.4 with zero extra accounts!
* **Option B (Console Write Access):** 
  *"Will engineers need to create and modify resources directly by clicking inside the GCP console?"*
  * 👉 **If YES:** Move to Question 2.

---

### Question 2: If engineers need write access, which identity model will we use?
* **Option A (Dedicated Admin Accounts):** 
  *"Will IT/Google Admin provision separate admin identities (e.g. `name.admin@appraiso.com`) that do not have an email inbox?"*
* **Option B (Role-Based Bundles with Single Email):** 
  *"Will engineers use their single corporate email (`name@appraiso.com`), but with granular least-privilege roles (e.g. `compute.instanceAdmin.v1`, `run.admin`) instead of primitive `Owner` or `Editor`?"*

---

### Question 3: Who holds the `Owner` role in the project?
* *"Can we confirm that the primitive `roles/owner` is restricted only to 1 or 2 break-glass / lead identities, and that regular developers will not be granted `Owner`?"*
  * 👉 **Why you ask this:** Giving regular engineers `Owner` is an automatic failure on CIS 5.4.

---

### What to Tell Me When You Come Back:
After your team answers:
1. If they say **"Terraform-only + Read-only Console"**: Tell me *"We are doing Terraform only."* We will finalize the GitOps compliance evidence!
2. If they say **"Dedicated admin emails"**: Tell me *"We will use dedicated admin accounts."* We will add them to the inventory!
3. If they say **"Single email with least-privilege roles"**: Tell me *"We will use our existing emails with least-privilege roles."* We will apply `infra/iam_baseline.tf`!
