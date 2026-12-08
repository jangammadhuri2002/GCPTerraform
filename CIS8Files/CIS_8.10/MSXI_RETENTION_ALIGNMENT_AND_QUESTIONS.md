# MSXI LevelBlue SIEM Integration & Retention Clarification Guide
## CIS Control 8.10 — Aligning GCP Short-Term Retention (30 Days) with SIEM Long-Term Storage (365+ Days)

**Related Document:** `LevelBlue GCP Sensor Integration Prerequisites (MSXI ISC, v1.0)`  
**Applies To:** Appraiso DEV (`newaiproject-510015`), UAT (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`)

---

## 1. Key Clarification: Does MSXI Ask Us to Delete GCP Logs?

**No.** MSXI's prerequisites document does **not** instruct Appraiso to delete its audit logs.

* The **7-day retention** referenced in Section 6 applies strictly to the **Pub/Sub message queue buffer**—meaning if the LevelBlue sensor goes offline temporarily, Pub/Sub buffers undelivered log messages for 7 days until the sensor pulls them.
* Once pulled by the LevelBlue sensor, **LevelBlue USM becomes the central long-term retention repository** for analysis, alerting, and compliance retention.

---

## 2. How Appraiso Retention Maps Across Systems

| Storage Layer | Where It Lives | Retention Duration | Cost & Governance Role |
| :--- | :--- | :--- | :--- |
| **GCP Admin Activity (`_Required`)** | Appraiso GCP Projects | **400 Days** (Automatic) | Free from Google; tracks IAM, compute, and admin changes. |
| **GCP Operational (`_Default`)** | Appraiso GCP Projects | **30 Days** (Default) | Short-term developer debugging & fast troubleshooting without paying high Cloud Logging storage fees. |
| **GCP Pub/Sub Buffer** | MSXI Central Project | **7 Days Minimum** | Transit replay queue only (protects against sensor downtime). |
| **LevelBlue SIEM (MSXI)** | MSXI LevelBlue USM | **Confirm 90d vs 365+d** | Primary SIEM monitoring, alerting, and long-term compliance store. |
| **GCP Coldline Backup (Fallback)** | Appraiso Archive Bucket | **400 Days** (`~$0.0012/GB`) | Optional independent backup in Cloud Storage Coldline (Bucket Lock) if LevelBlue retains < 365 days. |

---

## 3. Decision Matrix for CIS 8.10 (1-Year Retention Requirement)

* **Scenario A: MSXI confirms LevelBlue retains raw logs for 365+ days (1 year):**
  - Appraiso keeps `_Default` logs in GCP at **30 days** to optimize Cloud Logging costs.
  - GCP `_Required` automatically retains Admin Activity for **400 days** at zero cost.
  - LevelBlue SIEM serves as the official 1-year centralized compliance store (fulfilling CIS 8.10).

* **Scenario B: MSXI confirms LevelBlue only retains raw logs for 90 days:**
  - To meet CIS 8.10's 1-year requirement, Appraiso enables the automated **GCS Coldline Archive Bucket** (`terraform/main.tf` in `CIS_8.10/`).
  - Logs older than 30 days drop into ultra-cheap Coldline storage (`~$0.0012/GB/month`) locked for 400 days.

---

## 4. Ready-to-Send Message to MSXI / ISC Team

Copy and paste this exact message to confirm these requirements before deployment:

```text
Hi MSXI / ISC Team,

We are finalizing our CIS Control 8 (8.2 through 8.10) and Milestone M13 deliverables to integrate Appraiso (DEV, UAT, PROD) with the LevelBlue SIEM sensor as outlined in your Integration Prerequisites brief.

Before we apply the Terraform Log Router Sinks and Data Access configurations, could you please clarify these 6 simple details:

1. Centralized Logging Project ID:
   Do you have an existing Central Security Logging Project ID (under MSXI billing) we should stream to, or should we provision a new one?

2. Pub/Sub Topic & Service Account:
   Do you have an existing Pub/Sub topic name and LevelBlue Sensor Service Account email, or should our Terraform script create the topic and subscriber service account for you?

3. Sensor Deployment Model & Authentication:
   Is the LevelBlue sensor running as a GCP Compute Engine VM (using Workload Identity Federation) or as an external cloud-hosted sensor? (If external, please confirm if WIF is supported or provide the LevelBlue IP ranges / exception reference).

4. LevelBlue SIEM Log Retention Period (Important for CIS 8.10):
   Once logs leave our GCP Pub/Sub queue (7-day buffer) and enter LevelBlue USM, how many days does MSXI's LevelBlue contract retain our raw logs—is it 90 days or 365+ days (1 full year)?
   (We plan to keep our GCP _Default bucket at 30 days for cost optimization and rely on LevelBlue for long-term compliance retention, unless you require us to maintain a separate 400-day Coldline archive in GCP).

5. Confirmed Data Access Scope (Cost Control):
   Per Prerequisite 6, turning on DATA_READ and DATA_WRITE across Cloud SQL, Storage, Vertex AI, Pub/Sub, and Secret Manager generates high log volume. Please confirm all 7 services listed in Prerequisite 6 are approved within your contracted LevelBlue ingestion tier.

6. Test Receipt Confirmation (Closing M13):
   Once we enable the log sink, how should we verify test-event receipt in LevelBlue USM so we can officially sign off Milestone M13?

Thank you!
Appraiso Engineering Team
```
