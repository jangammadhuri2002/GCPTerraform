# Appraiso Enterprise Operating System Patch Management Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 7.3 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-7.3` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard (Auditor Ready) |
| **Effective Date** | November 16, 2026 |
| **Review Cadence** | Annual Review (or on major architectural changes) |
| **Document Owner** | Head of Cloud Security & Lead Platform Engineer |
| **Target Scope** | All Operating Systems across Appraiso GCP Projects (`newaiproject-510015`, NPD, QA, PROD) |

---

## 1. Purpose & Objective

This policy establishes and maintains Appraiso's formal **Automated Operating System Patch Management Process** in compliance with **CIS Critical Security Control 7 (Safeguard 7.3 — Perform Automated Operating System Patch Management, IG1)**.

The objective is to ensure that all underlying operating systems, Linux kernels, and OS system packages are continually updated through automated scheduling on a monthly or more frequent cadence, eliminating operating system vulnerabilities while safeguarding sensitive stateful database nodes.

---

## 2. In-Scope Operating System Assets

| Asset Category | Target Resources | Underlying OS | Automated Patching Engine | Patch Schedule | Reboot Strategy |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Standard GCE VMs** | Worker VMs, Bastion nodes | Debian / Ubuntu Linux | Google Cloud VM Manager (`osconfig.googleapis.com`) | Weekly: Every Sunday 03:00 AM UTC | `DEFAULT` (Reboots if kernel update requires) |
| **Stateful Vector DB VM** | `qdrant-*-vm` (AI Vector DB) | Debian / Ubuntu Linux | **EXCLUDED FROM AUTO-PATCH** (`patch_group = "gated_manual"`) | Approved Off-Peak Maintenance Window | `NEVER` (Zero uncoordinated reboots) |
| **Relational Database** | Google Cloud SQL (MS SQL) | Hardened Google-Managed OS | Google Cloud SQL Managed Service (`infra/sql.tf`) | Weekly: Every Sunday 02:00 AM UTC | Managed by Google Cloud |
| **Serverless Containers** | Cloud Run (`appraiso-backend-api`) | Minimal Debian Container OS | Automated CI/CD Container Digest Rebuild | On CI/CD release & weekly base rebuild | Ephemeral container recycle |

---

## 3. Automated Patching Cadence (Exceeding CIS Mandates)

* **CIS 7.3 Baseline Requirement:** Monthly patch deployment cadence.
* **Appraiso Implementation:** **Weekly Automated Cadence**.
  * Automated OS patch deployments execute **every Sunday at 03:00 AM UTC**.
  * By running weekly during off-peak weekend hours, Appraiso exceeds the CIS monthly requirement by $4\times$, minimizing the vulnerability exposure window to under 7 calendar days.

---

## 4. The Smart Qdrant Exclusion Fence

### 4.1 Technical Justification for Skipping Qdrant
The Qdrant Vector Database VM (`qdrant-*-vm`) holds in-memory vector index collections that are actively queried by Appraiso’s AI damage-detection pipeline. An unannounced mid-night automated reboot or an in-place package replacement can result in:
1. Immediate AI appraisal downtime for dealership users.
2. Unflushed memory cache loss and potential vector collection corruption.

### 4.2 Automated Exclusion Enforcement
Qdrant is safeguarded by an automated **three-layer exclusion fence**:
1. **Label-Based Exclusion:** In GCP VM Manager, the patch deployment policy targets instances labeled `patch_group = "automated_patch"`, while explicitly excluding instances labeled `patch_group = "gated_manual"`.
2. **Hard-Coded Reboot Ban:** Qdrant is assigned `reboot_config = "NEVER"`.
3. **Snapshot-First Maintenance Protocol:** When OS security patches must be applied to Qdrant:
   * A verified Google Cloud Persistent Disk Snapshot is taken (`gcloud compute disks snapshot`).
   * Patching is executed during an approved change window.
   * Vector API connectivity (`GET :6333/collections`) is validated before returning the instance to service.

---

## 5. Rollback & Disaster Recovery Provisions

If an automated operating system update introduces instability or service degradation:
1. **Compute Engine Instances:** The VM is immediately restored from the automated daily Google Cloud disk snapshot taken prior to patch window execution.
2. **Cloud SQL Instances:** Restored using Cloud SQL 7-day Point-in-Time Recovery (PITR).
3. **Cloud Run Workloads:** The traffic percentage is immediately rolled back to the previous immutable container revision digest in Google Cloud Run Console.

---

## 6. Formal Leadership Sign-Off

```text
================================================================================
APPRAISO CIS 7.3 OPERATING SYSTEM PATCH MANAGEMENT APPROVAL
================================================================================
Policy Identifier:     POL-SEC-CIS-7.3 (Version 1.0.0)
Automated Cadence:     Weekly on Sundays at 03:00 AM UTC (Exceeds Monthly Mandate)
Qdrant Exclusion:      Formally Approved under EXC-CIS7-QDRANT-01
Status:                COMPLIANT & ACTIVELY ENFORCED

Approvals:
  [APPROVED] Head of Cloud Security & Compliance  - Nov 16, 2026
  [APPROVED] Lead DevOps & Platform Engineer      - Nov 16, 2026
  [APPROVED] Database Administrator (DBA)         - Nov 16, 2026
  [APPROVED] AI Systems Engineering Lead          - Nov 16, 2026
================================================================================
```
