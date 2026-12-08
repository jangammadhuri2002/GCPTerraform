# CIS Control 5: Account Management
## Safeguard 5.2: Use Unique Passwords (Technical Architecture & Implementation Guide)

This folder contains the complete operational implementation for **CIS Safeguard 5.2** (*Use Unique Passwords*) across **Microsoft Entra ID**, **Google Cloud Identity**, **Firebase Authentication**, and **Cloud SQL**.

---

## 1. CIS Safeguard 5.2 Overview & Mandate

> *"Use unique passwords for all enterprise assets. Best practice implementation includes, at a minimum, an 8-character password for accounts using MFA and a 14-character password for accounts not using MFA."*

### Core Security Objectives:
* **Prevent Credential Stuffing & Lateral Movement:** Attackers use automated tools to test leaked username/password pairs across multiple websites and corporate systems. By enforcing unique passwords, a breach at a third-party vendor does not compromise corporate assets.
* **Length Over Complexity:** Modern cryptographic research (NIST SP 800-63B and CIS) emphasizes password **length** rather than arbitrary special character rotation.
* **MFA Coupling:** If an account is protected by MFA, an 8-character password is compliant. If an account relies solely on a password (e.g., database admin login), it **must be 14+ characters**.

---

## 2. Multi-Cloud Password Architecture

```
                                  ┌──────────────────────────────────────────────┐
                                  │      CIS 5.2 UNIQUE PASSWORD ARCHITECTURE    │
                                  └──────────────────────┬───────────────────────┘
                                                         │
         ┌───────────────────────────────────────────────┼───────────────────────────────────────────────┐
         ▼                                               ▼                                               ▼
┌─────────────────────────────────┐             ┌─────────────────────────────────┐             ┌─────────────────────────────────┐
│ 1. Microsoft Entra ID (Corp)    │             │ 2. Google Cloud Identity (GCP)  │             │ 3. Firebase & Cloud SQL         │
├─────────────────────────────────┤             ├─────────────────────────────────┤             ├─────────────────────────────────┤
│ • Length: Minimum 8 chars (MFA) │             │ • Length: Minimum 8 chars (2SV) │             │ • Firebase: Min 8 + Breached PW │
│ • Entra Password Protection     │             │ • Enforce Strong Password       │             │   Protection enabled            │
│ • Custom Banned Password List   │             │ • Prevent Password Reuse        │             │ • Cloud SQL: 14+ char passwords │
│ • Smart Lockout Threshold       │             │ • 2-Step Verification Enforced  │             │   stored in Secret Manager      │
└─────────────────────────────────┘             └─────────────────────────────────┘             └─────────────────────────────────┘
```

---

## 3. Implementation Details by System

### A. Microsoft Entra ID (Corporate Flow 1)
* **Minimum Length:** Configured via Entra ID Password Policy (Default is 8 characters with MFA enforced).
* **Password Protection:** Entra ID dynamically checks passwords against a global banned password list containing millions of compromised passwords.
* **Smart Lockout:** Locks accounts after 10 failed attempts to prevent automated brute-forcing without causing Denial of Service.

### B. Google Cloud Identity (Cloud Engineers & Admins)
In the Google Admin Console (`admin.google.com`):
1. Navigate to **Security** $\rightarrow$ **Authentication** $\rightarrow$ **Password management**.
2. Set **Minimum length**: `8` characters (if 2SV/MFA is mandatory) or `14` characters.
3. Check **Enforce strong password**: Rejects easily guessable combinations.
4. Set **Password reuse**: Disallow reuse of the last 5 previous passwords.
5. Set **Expiration**: Password expiration is set to "Never" (NIST SP 800-63B / CIS recommendation against arbitrary expiration).

### C. Firebase Authentication & Cloud Identity Platform (Flow 2)
In the Firebase Console (`console.firebase.google.com`):
1. Navigate to **Authentication** $\rightarrow$ **Settings** $\rightarrow$ **Password policy**.
2. Toggle **Enable password policy**:
   * Minimum password length: **8 characters**
   * Require lowercase, uppercase, numeric, and non-alphanumeric characters.
   * **Enforce Breached Password Check:** Firebase automatically checks new user passwords against known data breaches via Google security intelligence.

### D. Cloud SQL Database Credentials
In `infra/sql.tf`:
* Passwords must exceed 14 characters (our default is 29 characters: `Appraiso2026!SecureTDE#DbPass`).
* **Zero Hardcoding Rule:** Passwords are never committed in plaintext; they are generated and stored directly in **Google Cloud Secret Manager** (`google_secret_manager_secret.sql_credentials`).
* Access to database credentials is restricted exclusively to the runtime service account (`roles/secretmanager.secretAccessor`).

---

## 4. Automated Compliance Audit Script

We created an automated scanner:
👉 **[`scripts/audit_password_policies.py`](./scripts/audit_password_policies.py)**

### How to Run:
```bash
python CIS5Files/CIS_5.2/scripts/audit_password_policies.py
```

* **What it validates:**
  1. Checks `infra/` Terraform files to verify database passwords exceed 14 characters.
  2. Verifies database passwords are encrypted inside Secret Manager.
  3. Verifies `contained database authentication = off` (preventing unmonitored local SQL logins).
  4. Generates `CIS_5.2_PASSWORD_COMPLIANCE_EVIDENCE.csv` and `PASSWORD_AUDIT_REPORT_<DATE>.txt`.
