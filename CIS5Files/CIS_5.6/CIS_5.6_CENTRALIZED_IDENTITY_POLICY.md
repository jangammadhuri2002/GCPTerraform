# Appraiso Information Security Standard
## Document ID: SEC-POL-CIS-5.6
### Policy: Centralized Account Management & Identity Provider Standard

---

## 1. Objective & Purpose
This policy formally establishes the requirement that all user, workforce, and application accounts across Appraiso cloud platforms must be centralized under designated, authoritative Identity Providers (IdPs).

This policy enforces full organizational compliance with **CIS Critical Security Control 5, Safeguard 5.6 (Centralize Account Management)**.

---

## 2. Policy Statements

### 2.1 Dual-Directory Centralization Architecture
Appraiso strictly enforces an isolated dual-directory architecture to segregate internal corporate administrative access from external application clients:
1. **Authoritative Workforce Directory (Flow 1):**
   * **Microsoft Entra ID (Azure AD)** is designated as the sole authoritative Identity Provider for all internal workforce employees, contractors, DevOps engineers, and administrators.
   * All access to corporate SaaS, code repositories, Google Cloud Web Console, and infrastructure deployment pipelines must authenticate through Microsoft Entra ID via Single Sign-On (SSO / SAML 2.0 / OIDC).
2. **Authoritative Application Directory (Flow 2):**
   * **Google Cloud Identity Platform / Firebase Authentication** is designated as the centralized identity and authentication broker for all customer, tenant, and client-facing users.
   * Direct, unmanaged user credential tables in relational databases are strictly prohibited.

### 2.2 Strict Prohibition of Unmanaged / Rogue Accounts
1. **Zero Shadow Accounts:** Creation of standalone, unmonitored local user accounts on cloud virtual machines, operating systems, or application databases is strictly prohibited.
2. **Mandatory Inventory Reconciliation:** Every active identity must map to an authoritative entry in the centralized inventory register (`CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv`).

### 2.3 Centralized Lifecycle & Deprovisioning
1. **Single Point of Revocation:** When an employee or contractor is terminated, corporate IT shall disable the account in Microsoft Entra ID. This single action must terminate active session tokens across all federated platforms.
2. **Quarterly Cross-Directory Audit:** Security operations shall execute an automated quarterly reconciliation between Microsoft Entra ID, Google Cloud IAM, and Cloud SQL to identify and eliminate orphaned or unlinked identities.

---

## 3. Violations & Governance Enforcement
Any discovered account operating outside of the authorized directories (Microsoft Entra ID or Google Identity Platform) shall be classified as an unauthorized "shadow account", immediately disabled, and investigated.

---

## 4. Policy Approval Sign-Off

| Role | Name | Signature | Date |
|:---|:---|:---|:---|
| **Chief Information Security Officer** | Security Lead | ___________________________ | 2026-11-06 |
| **Lead DevOps Engineer** | Preeti Boddeti | ___________________________ | 2026-11-06 |
| **Compliance Officer** | CIS Audit Lead | ___________________________ | 2026-11-06 |
