# Appraiso Information Security Standard
## Document ID: SEC-POL-CIS-5.4
### Policy: Administrative Privileges & Least-Privilege Access Standard

---

## 1. Purpose & Scope
This policy mandates the strict separation of administrative privileges from general day-to-day user activities across all Appraiso cloud platforms, including **Google Cloud Platform (GCP)**, **Google Cloud Identity**, **Firebase**, **Cloud SQL**, and **Microsoft Entra ID**.

This policy formally enforces compliance with **CIS Critical Security Control 5, Safeguard 5.4 (Restrict Administrator Privileges)**.

---

## 2. Policy Statements

### 2.1 Separation of Computing Activities
1. General computing activities, including internet browsing, reading email, participating in corporate messaging (Slack/Teams), and productivity suite operations, must **never** be performed from accounts holding elevated or administrative rights.
2. Standard workforce accounts (e.g. `preeti.boddeti@msxint.com`) must hold zero Owner, Editor, or Project IAM Admin roles.

### 2.2 Designated Project Administrator (Gatekeeper Pattern)
1. **Single Admin Principle:** Project ownership, API enablement, and IAM role assignment authority are concentrated strictly within a dedicated, designated administrator account (`designated_project_admin_members`).
2. **Dedicated Purpose:** This administrator account is used strictly and exclusively for executing administrative approvals and managing cloud IAM configuration. It is never used for general workforce operations or email reading.

### 2.3 Role Assignment Request Workflow
1. **Centralized Gatekeeper:** Any engineer, developer, or specialist requiring access to cloud services (Compute, Cloud SQL, Firebase, Cloud Run) must submit a formal role request to the Designated Project Administrator.
2. **Justification Review:** The Designated Administrator verifies that the requested access conforms strictly to the principle of least privilege.
3. **Controlled Provisioning via Terraform:** Approved roles are provisioned exclusively by updating `infra/iam_baseline.tf` and deploying via CI/CD. Direct ad-hoc console granting is prohibited.

### 2.4 Prohibition of Primitive Roles
1. The assignment of primitive Google Cloud roles (`roles/owner` and `roles/editor`) to human workforce identities is strictly prohibited in production environments.
2. Access must be provisioned using granular, service-specific IAM roles (e.g., `roles/compute.instanceAdmin.v1`, `roles/run.admin`, `roles/cloudsql.client`).

### 2.5 Multi-Factor Authentication Mandate
All identities possessing elevated administrative rights must have hardware-backed or software-based Multi-Factor Authentication (MFA / 2SV) enforced without exemption.

---

## 3. Violations & Enforcement
Any detected instance of an administrative identity being utilized for general email browsing or personal computing shall be investigated as a security incident and subject to immediate credential revocation.

---

## 4. Policy Approval Sign-Off

| Role | Name | Signature | Date |
|:---|:---|:---|:---|
| **Chief Information Security Officer** | Security Lead | ___________________________ | 2026-11-05 |
| **Cloud Engineering Lead** | Preeti Boddeti | ___________________________ | 2026-11-05 |
| **Lead DevOps Architect** | Appraiso Platform Lead | ___________________________ | 2026-11-05 |
