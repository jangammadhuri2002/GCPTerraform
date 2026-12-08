# Appraiso: New GCP Project Compliance Onboarding Guide
## How to Scan & Audit Any New GCP Project Next Week in Under 60 Seconds

When your client or organization provides you with the new GCP project next week, you don't need to write any new code or reconfigure scripts. The entire system is built to **automatically discover and audit any new project**.

---

### Step 1: Tell Google Cloud Which Project You Are Working On

Open PowerShell and set your active project:

```powershell
gcloud config set project YOUR_NEW_PROJECT_ID
```
*(Replace `YOUR_NEW_PROJECT_ID` with the actual project ID they give you, e.g. `appraiso-production-8910`)*

---

### Step 2: Run the 1-Click Service Account Audit (CIS 5.5)

Run this single command:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS5Files\CIS_5.5\scripts\collect_and_audit_service_accounts.ps1"
```

#### What happens automatically:
1. **Auto-Detection:** The script automatically detects `YOUR_NEW_PROJECT_ID`.
2. **Auto-Discovery:** It talks to Google Cloud and finds **every single machine account** in that new project.
3. **Key Scanner:** It checks every account to ensure **0 dangerous `.json` keys** have been downloaded.
4. **Instant Audit Report:** It generates an updated spreadsheet ([`CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv`](./CIS_5.5/CIS_5.5_SERVICE_ACCOUNT_INVENTORY.csv)) and a signed audit report ready for your client!

> [!TIP]
> **Explicit Project Flag:** You can also target any project directly without changing your gcloud settings by passing `-ProjectId`:
> ```powershell
> powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS5Files\CIS_5.5\scripts\collect_and_audit_service_accounts.ps1" -ProjectId "YOUR_NEW_PROJECT_ID"
> ```

---

### Step 3: Run the 1-Click Master Account Inventory (CIS 5.1)

To scan all human users and IAM roles in the new project:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS5Files\CIS_5.1\scripts\auto_collect_and_audit.ps1" -ProjectId "YOUR_NEW_PROJECT_ID"
```

---

### Step 4: Deploy the Least-Privilege IAM Baseline via Terraform (CIS 5.4)

When you are ready to configure permissions in the new project:

1. Create a `terraform.tfvars` file inside `d:\appraiso-demo\infra\`:
   ```hcl
   project_id = "YOUR_NEW_PROJECT_ID"
   environment = "prod"

   # Designated Admin (Single Gatekeeper for role requests)
   designated_project_admin_members = [
     "user:admin.appraiso@msxint.com"
   ]

   # Cloud Engineers (Least privilege - No Owner/Editor)
   cloud_engineer_members = [
     "user:preeti.boddeti@msxint.com"
   ]
   ```

2. Run Terraform:
   ```bash
   cd infra
   terraform init
   terraform apply
   ```

3. Google Cloud will automatically configure the exact least-privilege roles without anyone needing to click around manually in the console!
