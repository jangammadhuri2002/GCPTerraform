# Appraiso Information Security Standard
## Document ID: SEC-POL-CIS-5.3
### Policy: Inactive and Dormant Account Disablement Policy

---

## 1. Purpose & Scope
This policy mandates the continuous monitoring, identification, and timely disablement of inactive user accounts across all Appraiso enterprise environments, including **Google Cloud Platform (GCP)**, **Google Cloud Identity**, **Firebase Authentication**, **Cloud SQL**, and **Microsoft Entra ID**.

This policy formally enforces compliance with **CIS Critical Security Control 5, Safeguard 5.3 (Disable Dormant Accounts)**.

---

## 2. Policy Statements & Standards

1. **The 45-Day Inactivity Rule:**
   * Any user account that demonstrates zero successful authentications or interactive activity for **forty-five (45) consecutive calendar days** shall be classified as **Dormant**.
   * All Dormant accounts must be immediately transitioned to a **Disabled** or **Suspended** state.

2. **Preference for Disablement Over Deletion:**
   * To maintain historical audit integrity, forensic traceability, and prevent broken database object ownership, dormant accounts must be **disabled/suspended** rather than permanently deleted until a minimum of 90 days following formal offboarding.

3. **Pre-Dormancy Notification (Day 35 Warning):**
   * Where automated workflows exist, users approaching 35 days of inactivity should receive an automated notice prompting them to authenticate if legitimate business need persists.

4. **Re-activation Procedure:**
   * Once disabled for dormancy, an account cannot be re-enabled without a formal IT Service Ticket signed by the user's direct line manager confirming ongoing employment and business necessity.

---

## 3. Exceptions & Special Account Types

| Account Type | Standard Applied | Rationale / Compensating Controls |
| :--- | :--- | :--- |
| **Emergency Break-Glass Accounts** | **Exempt from 45-Day Disablement** | Emergency accounts must remain available during IdP outages. Monitored via Zero Sign-In alerts; any authentication triggers a P1 security incident. |
| **Service Accounts / Non-Human Workloads** | Governed under CIS 5.5 | Non-interactive identities are audited separately for automated key rotation and workload activity. |

---

## 4. Compliance Auditing & Verification

* **Audit Frequency:** Dormant account scans are executed automatically and reviewed on a **quarterly basis** in alignment with CIS 5.1 reviews.
* **Target Metric:** **0% Active Dormant Accounts.** At no point during formal compliance evaluations may any active account possess an inactive duration exceeding 45 days without an approved exception ticket.

---

**Approved by:**
Chief Information Security Officer: ___________________________  Date: ______________
Head of Infrastructure / DevOps:   ___________________________  Date: ______________
