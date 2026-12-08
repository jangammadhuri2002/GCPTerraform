# CIS Control 5: Account Management
## CIS 5.1 Implementation: Multi-Cloud Master Account Inventory & Quarterly Governance

This folder contains the complete operational implementation for **CIS Safeguard 5.1** (*Establish and Maintain an Inventory of Accounts*) for Appraiso across **Microsoft Entra ID**, **Google Cloud Platform (GCP)**, and **Cloud Identity Platform / Firebase**.

---

## 1. What CIS 5.1 Demands & How We Satisfy It

| CIS 5.1 Requirement | What the Auditor Checks | How It Is Implemented Here |
| :--- | :--- | :--- |
| **All Accounts Tracked** | Both user and administrative accounts across all enterprise assets. | **Flow 1** (Entra ID $\rightarrow$ GCP/App) + **Flow 2** (Cloud Identity Platform / Firebase). |
| **Mandatory Attribute 1** | Person's Real Name (no anonymous shared accounts). | `person_full_name` column mapped to verified legal identity. |
| **Mandatory Attribute 2** | Username / Identifier. | `username_email` (UPN / corporate email). |
| **Mandatory Attribute 3** | Start Date. | `start_date` (account provisioning / onboarding date). |
| **Mandatory Attribute 4** | Stop Date. | `stop_date` (contract expiry date for contractors; N/A for permanent staff). |
| **Mandatory Attribute 5** | Department. | `department` (business unit / cost center). |
| **Quarterly Validation** | Documented authorization review at least every 90 days. | `QUARTERLY_REVIEW_SOP_AND_EVIDENCE.md` + quarterly sign-off logs. |

---

## 2. Directory Structure

```
CIS5Files/CIS_5.1/
├── README.md                                         <- You are here (Architecture & Script Execution Guide)
├── CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv              <- The unified, audit-ready master inventory
├── FLOW1_ENTRA_ID_INVENTORY.csv                      <- Detailed inventory for Entra ID & Federated GCP Users
├── FLOW2_IDENTITY_PLATFORM_FIREBASE_INVENTORY.csv    <- Detailed inventory for Cloud Identity Platform & Firebase
├── QUARTERLY_REVIEW_SOP_AND_EVIDENCE.md              <- Step-by-step SOP & Audit Sign-Off Evidence template
└── scripts/
    ├── process_entra_and_reconcile.py                <- Ingests Entra ID export & builds master inventory
    └── run_quarterly_reconcile.py                    <- Automated quarterly cross-check & ghost account detection
```

---

## 3. The Two Identity Flows

```
                               ┌────────────────────────────────────────────────────────┐
                               │                 APPRAISO IDENTITY LANDSCAPE            │
                               └───────────────────────────┬────────────────────────────┘
                                                           │
                        ┌──────────────────────────────────┴──────────────────────────────────┐
                        ▼                                                                     ▼
         ┌───────────────────────────────┐                                     ┌───────────────────────────────┐
         │ FLOW 1: Corporate Federated   │                                     │ FLOW 2: Cloud Identity        │
         │         (Microsoft Entra ID)  │                                     │         Platform / Firebase   │
         ├───────────────────────────────┤                                     ├───────────────────────────────┤
         │ • Source: Microsoft Entra ID  │                                     │ • Source: GCP Identity Plat.  │
         │ • Targets: GCP Console & App  │                                     │   or Firebase Authentication  │
         │ • Users: Cloud Eng, Admins,   │                                     │ • Targets: App internal users,│
         │   Corporate App Users         │                                     │   app admins, support staff   │
         │ • SSO: Redirects to Microsoft │                                     │ • Auth: Native token / email  │
         │ • Offboarding: Centralized    │                                     │ • Offboarding: In GCIP/Fireb. │
         └───────────────────────────────┘                                     └───────────────────────────────┘
```

---

## 4. Reference Scripts & Execution Commands

### Command 1: Ingest Initial Entra ID Export & Build Master Inventory

Use this script when you receive or download an export (`.csv` or `.xlsx`) from Microsoft Entra ID to populate the CIS 5.1 inventory.

```bash
python CIS5Files/CIS_5.1/scripts/process_entra_and_reconcile.py --entra-file "CIS5Files/CIS_5.1/entra_users.csv"
```

* **What it does:**
  * Auto-detects column names (Display Name, UPN/Email, Department, Created Date, Status).
  * Automatically populates `CIS5Files/CIS_5.1/CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`.
  * Flags missing required fields (e.g. unassigned departments, missing start dates).

---

### Command 2: Run Quarterly Cross-Check & Ghost Account Detection

Use this script every 90 days to cross-reference your active Microsoft Entra ID directory against your GCP IAM permissions.

```bash
python CIS5Files/CIS_5.1/scripts/run_quarterly_reconcile.py --entra "CIS5Files/CIS_5.1/entra_users.csv" --gcp "CIS5Files/CIS_5.1/gcp_users.txt"
```

* **What it does:**
  * **Detects Ghost Accounts:** Accounts marked *Disabled* in Entra ID that still have active roles in GCP or Firebase.
  * **Detects Shadow Accounts:** Accounts in GCP that are completely missing from corporate Entra ID (e.g. personal `@gmail.com`).
  * **Generates Output Reports:**
    * `CIS5Files/CIS_5.1/FLAGGED_ACCOUNTS_ACTION_REQUIRED.csv` (Specific accounts to revoke immediately).
    * `CIS5Files/CIS_5.1/QUARTERLY_RECONCILIATION_REPORT_<DATE>.txt` (Auditor-ready sign-off report).

---

### Command 3: Sync & Audit Google Cloud Identity & Firebase (Flow 2)

Use this script to manage, inventory, and audit all **Google Cloud Identity** corporate accounts and **Identity Platform / Firebase Authentication** accounts.

```bash
# Normal Sync: Ingests into Flow 2 CSV & Master Account Inventory
python CIS5Files/CIS_5.1/scripts/manage_cloud_identity_users.py \
  --cloud-identity-csv "CIS5Files/CIS_5.1/cloud_id_users.csv" \
  --identity-platform-json "CIS5Files/CIS_5.1/identity_platform_users.json" \
  --mode sync

# Quarterly Audit: Flags Suspended accounts, Inactive/Dormant users (> 45 days), and Admins
python CIS5Files/CIS_5.1/scripts/manage_cloud_identity_users.py \
  --cloud-identity-csv "CIS5Files/CIS_5.1/cloud_id_users.csv" \
  --identity-platform-json "CIS5Files/CIS_5.1/identity_platform_users.json" \
  --mode quarterly
```

* **What it does:**
  * Ingests Google Admin Directory and Firebase Auth users into [`FLOW2_IDENTITY_PLATFORM_FIREBASE_INVENTORY.csv`](./FLOW2_IDENTITY_PLATFORM_FIREBASE_INVENTORY.csv).
  * Consolidates them into [`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`](./CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv).
  * **Flags Suspended Accounts:** Accounts suspended in Google Admin that require formal offboarding confirmation.
  * **Detects Dormant Accounts (CIS 5.3):** Accounts with no login for > 45 days.
  * **Generates Output Report:** `CLOUD_IDENTITY_QUARTERLY_AUDIT_<DATE>.txt` with auditor sign-off section.

---

### How to Generate the Input Files

1. **Entra ID Export (`entra_users.csv`):**
   * Go to **Microsoft Entra Admin Center** (`entra.microsoft.com`) $\rightarrow$ **Users** $\rightarrow$ **All users** $\rightarrow$ Click **Download users**.
   * Save the downloaded file to `CIS5Files/CIS_5.1/entra_users.csv`.

2. **GCP IAM Export (`gcp_users.txt`):**
   * In Google Cloud Shell or terminal, run:
     ```bash
     gcloud asset search-all-iam-policies --scope="organizations/YOUR_ORG_ID" --format="value(policy.bindings.members)" > CIS5Files/CIS_5.1/gcp_users.txt
     ```
     *(Or for a single project: `gcloud projects get-iam-policy YOUR_PROJECT_ID --format="value(bindings.members)" > CIS5Files/CIS_5.1/gcp_users.txt`)*

3. **Google Cloud Identity Export (`cloud_id_users.csv`):**
   * Go to **Google Admin Console** (`admin.google.com`) $\rightarrow$ **Directory** $\rightarrow$ **Users** $\rightarrow$ Click **Download users** (CSV).
   * Save to `CIS5Files/CIS_5.1/cloud_id_users.csv`.

4. **Identity Platform / Firebase Export (`identity_platform_users.json`):**
   * In Cloud Shell or terminal, run:
     ```bash
     gcloud identity-platform users list --format=json > CIS5Files/CIS_5.1/identity_platform_users.json
     ```
     *(Or via Firebase CLI: `firebase auth:export CIS5Files/CIS_5.1/identity_platform_users.json --format=json`)*

