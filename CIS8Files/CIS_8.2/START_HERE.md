# CIS 8.2 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Active Log Collection, Data Access Enablement & LevelBlue SIEM Integration

📄 **[📥 Official MSXI & Auditor Submission Word Document (.docx)](./Appraiso_CIS_8.2_LevelBlue_SIEM_Integration_Prerequisites.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report](./Appraiso_CIS_8.2_LevelBlue_SIEM_Integration_Prerequisites.html)** *(Press Ctrl+P to save as PDF)*  
💬 **[👉 WHAT TO ASK MSXI TEAM & STEP-BY-STEP MANUAL](./WHAT_TO_ASK_MSXI_TEAM_STEP_BY_STEP.md)** *(Start here! Email template & WIF guide)*  
📘 **[Complete Technical Architecture Guide](./MSXI_LEVELBLUE_INTEGRATION_GUIDE.md)**  
📊 **[Data Access Audit Log Specification (Prereq 6)](./DATA_ACCESS_AUDIT_LOG_SPECIFICATION.md)**  

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.2 (Collect Audit Logs)** and **Milestone M13**, MSXI's corporate SIEM (**LevelBlue**, formerly AT&T Cybersecurity) needs to pull security logs from Appraiso's **DEV, UAT, and PROD** environments.

* **What is ALREADY collecting?**  
  Admin Activity logs (creating/updating buckets, databases, IAM) are **already active** across all projects.
* **What needs to be ENABLED for LevelBlue?**  
  MSXI Prerequisite 6 requires turning on **Data Access logs** (`DATA_READ` and `DATA_WRITE`) for 7 services (Cloud Storage, Cloud SQL, Secret Manager, Vertex AI, Cloud Run, Pub/Sub, Artifact Registry).
* **How do logs reach LevelBlue?**  
  An Aggregated Log Sink sends logs to a Pub/Sub topic in MSXI's Central Logging Project, where LevelBlue pulls them into their 24/7 SOC.

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Tool Does What?

| What We Are Doing | What is the INPUT? (Source) | Which SCRIPT / IAC handles it? | What is the OUTPUT? (Auditor / MSXI Deliverable) |
| :--- | :--- | :--- | :--- |
| **Full Terraform Deployment** | GCP Project IDs & Pub/Sub Topic name | 🏗️ [`terraform/main.tf`](./terraform/main.tf) | Provisions Topic (7-day buffer), Pull Sub, Dead-Letter, Sink & Sensor SA |
| **Activate 7 Data Access Logs (1-Click)** | Target Project ID (e.g. `newaiproject-510015`) | ⚡ [`scripts/enable_data_access_logs.ps1`](./scripts/enable_data_access_logs.ps1) | Merges `DATA_READ` & `DATA_WRITE` into IAM policy without breaking existing roles |
| **Audit LevelBlue Readiness (1-Click)** | Target Project ID | 🔍 [`scripts/verify_levelblue_readiness.ps1`](./scripts/verify_levelblue_readiness.ps1) | • `MSXI_LEVELBLUE_READINESS_SCORECARD.csv`<br>• `MSXI_LEVELBLUE_READINESS_REPORT.md` |
| **Verify Live Log Streams** | Target Project ID | 📋 [`scripts/verify_live_log_collection.ps1`](./scripts/verify_live_log_collection.ps1) | Extracts 5 live sample admin logs for auditor proof |

---

## 3. What to Do Next Week When Real Account Access Arrives (3 Simple Steps)

```
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                       YOUR 3-STEP ROADMAP NEXT WEEK                         │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  STEP 1: Send MSXI the Questionnaire (Day 1)                                │
  │  • Open MSXI_LEVELBLUE_INTEGRATION_GUIDE.md (Section 4).                    │
  │  • Send the 5 questions to the MSXI ISC team to get their Central Logging   │
  │    Project ID and approved Pub/Sub topic name.                              │
  │                                                                             │
  │  STEP 2: Activate Data Access Audit Logs (Day 2)                            │
  │  • In PowerShell, run ONE command:                                          │
  │    .\CIS8Files\CIS_8.2\scripts\enable_data_access_logs.ps1 -ProjectId "YOUR_ID"│
  │    (Instantly activates Data Access logs across the 7 required services)     │
  │                                                                             │
  │  STEP 3: Deploy Terraform or Log Sink (Day 3)                               │
  │  • Open CIS8Files/CIS_8.2/terraform/terraform.tfvars and paste project IDs. │
  │  • Run: terraform apply                                                     │
  │                                                                             │
  │  RESULT: Logs stream to LevelBlue, Milestone M13 is closed, and CIS 8.2 is   │
  │          100% verified and compliant!                                       │
  └─────────────────────────────────────────────────────────────────────────────┘
```
