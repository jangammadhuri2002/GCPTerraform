# Appraiso Information Security Standard
## Document ID: SEC-POL-CIS-5.2
### Policy: Enterprise Password and Credential Management Standard

---

## 1. Purpose & Scope
This policy defines the minimum technical standards for password construction, uniqueness, storage, and lifecycle management for all accounts across Appraiso assets, including **Microsoft Entra ID**, **Google Cloud Platform (GCP)**, **Firebase**, and **Cloud SQL**.

This policy satisfies **CIS Critical Security Control 5, Safeguard 5.2 (Use Unique Passwords)**.

---

## 2. Password Specifications & Complexity Matrix

| Account Type | Multi-Factor Authentication (MFA) | Minimum Password Length | Complexity Requirements | Password History / Reuse | Maximum Age |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Corporate Workforce (Entra ID)** | **Mandatory** | **8 Characters** | Entra Dynamic Banned Passwords | Disallow last 10 passwords | None (Change upon compromise) |
| **GCP Cloud Engineers & Admins** | **Mandatory** | **8 Characters** (14 recommended) | Google Strong Password Check | Disallow last 5 passwords | None |
| **Application Users (Firebase / GCIP)** | Optional / Conditional | **8 Characters** | Lowercase, Uppercase, Number, Symbol | Checked against breached lists | None |
| **Cloud SQL Database Logins** | Not Applicable (System Login) | **14+ Characters** (Current: 29 chars) | Letters, Numbers, Symbols | Not Applicable | Annual or on compromise |
| **Service Accounts / Automation** | Not Applicable | **ZERO PASSWORDS** | Uses Google Workload Identity / IAM | Not Applicable | 90-day key rotation if keys used |

---

## 3. Enforcement Mechanisms

1. **Password Uniqueness:**
   * Enterprise personnel are strictly prohibited from reusing corporate passwords across personal websites, third-party non-corporate services, or between different environment tiers (e.g. dev vs prod).
2. **Prohibition of Common & Default Passwords:**
   * All accounts must be screened against known compromised credentials via Entra Password Protection and Google Security Intelligence.
   * Default vendor passwords must be changed immediately prior to placing any asset into service.
3. **Secure Credential Storage:**
   * Passwords must **never** be stored in cleartext in scripts, code repositories, environment variables, or spreadsheets.
   * All database and API credentials must reside in **Google Cloud Secret Manager** or **Azure Key Vault**.
4. **Account Lockout Policy:**
   * Accounts are temporarily locked after **10 consecutive invalid sign-in attempts** to mitigate automated brute-force attacks.

---

## 4. Policy Compliance & Attestation

* **Annual Review Cadence:** This policy is reviewed annually or following significant changes to identity infrastructure.
* **Exceptions:** Any exception to the 14-character non-MFA requirement must be formally approved by the Chief Information Security Officer (CISO) and logged with compensating controls.

---

**Approved by:**
CISO / Security Leadership: ___________________________  Date: ______________
Head of Engineering:        ___________________________  Date: ______________
