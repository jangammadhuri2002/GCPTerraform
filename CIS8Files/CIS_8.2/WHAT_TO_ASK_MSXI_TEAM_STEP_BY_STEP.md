# What to Ask the MSXI Team & Step-by-Step Guide
## Zero-Confusion Field Manual: Projects, Service Accounts, WIF & Terraform

---

## 1. Quick Answers to Your Big Questions (No Jargon)

### Question 1: "Are we requesting a new Project for the logs?"
> **YES.**  
According to MSXI’s own document (Prerequisite 1), the logs must **NOT** sit inside your Appraiso app projects (DEV, UAT, PROD).  
* They must go into a dedicated **Centralized Security Logging Project**.
* **Who owns and pays for it?** **MSXI must own and pay for it**, not Miracle.
* **What you ask MSXI:** *"Do you already have an existing Central Logging Project ID we should route to, or do we need to create a new one under MSXI's billing?"*

---

### Question 2: "Are we requesting a new Service Account?"
> **There are TWO Service Accounts involved. Here is who creates what:**

1. **Service Account #1: The Log Sink Service Account (The "Log Sender")**
   * **Do we ask MSXI for this?** **NO.** Google Cloud creates this automatically the moment we create the Log Sink.
   * **What it does:** It pushes logs from Appraiso into the Pub/Sub topic.
   * **What permission it needs:** `roles/pubsub.publisher` on the topic.

2. **Service Account #2: The LevelBlue Sensor Service Account (The "Log Reader")**
   * **Do we ask MSXI for this?** **YES.** 
   * **What it does:** LevelBlue uses this identity to log into GCP, read messages from the Pub/Sub queue, and send them to the LevelBlue SOC.
   * **What you ask MSXI:** *"Will the LevelBlue team provide their own Sensor Service Account, or should we create one named `levelblue-sensor-subscriber` for them?"*

---

### Question 3: "Are we trying to do this with Terraform and WIF? Teach me!"
> **YES! Here is how Terraform and WIF work together like a secure handshake:**

#### A. Why WIF (Workload Identity Federation)?
* In the old days, when an external tool (like GitHub Actions or LevelBlue) wanted to talk to GCP, engineers downloaded a **JSON Secret Key file**.
* But JSON key files get leaked, stolen, or accidentally committed to GitHub.
* MSXI has a strict security rule: **NO JSON KEY FILES ALLOWED (`disableServiceAccountKeyCreation`)**.
* **WIF is the modern, keyless solution:** Instead of a password or key file, GCP and the external tool exchange temporary cryptographic tokens. It is 100% keyless and safe.

#### B. How We Use WIF & Terraform in Appraiso:
1. **GitHub Actions ➔ WIF ➔ Terraform:**
   * Your GitHub repository (`SnehaMadhuriJangam/appraisoterraform`) connects to GCP via the WIF pool `appraiso-msxi-wif`.
   * Terraform runs keylessly to deploy the log sink, Pub/Sub topic, and audit configs!
2. **LevelBlue Sensor ➔ WIF:**
   * If the LevelBlue sensor VM runs inside GCP, it uses Google’s metadata identity (zero keys needed!).
   * If it runs outside GCP, LevelBlue uses WIF to pull logs without saving a permanent JSON key on disk.

---

## 2. Exactly What to Send to the MSXI Team (Copy-Paste Message)

You can copy and paste this message directly into an email or Microsoft Teams chat to your MSXI contact:

```text
Hi MSXI / ISC Team,

We are finalizing our CIS Control 8 (8.2 through 8.10) and Milestone M13 deliverables to integrate Appraiso (DEV, UAT, PROD) with the LevelBlue SIEM sensor as outlined in your Integration Prerequisites brief.

Before we apply the Terraform Log Router Sinks and Data Access configurations, could you please clarify these 6 simple details:

1. Centralized Logging Project ID:
   Do you have an existing Central Security Logging Project ID (under MSXI billing) we should stream to, or should we provision a new one?

2. Pub/Sub Topic & Service Account:
   Do you have an existing Pub/Sub topic name and LevelBlue Sensor Service Account email, or should our Terraform script create the topic and subscriber service account for you?

3. Sensor Deployment Model & Authentication:
   Is the LevelBlue sensor running as a GCP Compute Engine VM (using Workload Identity Federation / metadata) or as an external cloud-hosted sensor? (If external, please confirm if WIF is supported or provide the LevelBlue IP ranges / exception reference).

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

---

## 3. Your Step-by-Step Action Plan (Where Shall I Start?)

```
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 YOUR 4-STEP EXECUTION ROADMAP NEXT WEEK                     │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  STEP 1: SEND THE QUESTIONS (Day 1)                                         │
  │  • Copy the message in Section 2 above and email it to the MSXI team.       │
  │                                                                             │
  │  STEP 2: ACTIVATE DATA ACCESS LOGS (Day 2)                                  │
  │  • While waiting for MSXI's reply, turn on Data Access logs on your real    │
  │    GCP project using our 1-click script:                                    │
  │    .\CIS8Files\CIS_8.2\scripts\enable_data_access_logs.ps1 -ProjectId "ID"  │
  │    (This fulfills CIS 8.2 & MSXI Prerequisite 6 immediately!)               │
  │                                                                             │
  │  STEP 3: FILL IN TERRAFORM VARIABLES (Day 3)                                │
  │  • When MSXI replies with the project ID and topic name:                    │
  │    Open: CIS8Files/CIS_8.2/terraform/terraform.tfvars                       │
  │    Paste: appraiso_project_id = "..."                                       │
  │           central_logging_project_id = "..."                                │
  │                                                                             │
  │  STEP 4: RUN TERRAFORM APPLY (Day 4)                                        │
  │  • Run: terraform apply                                                     │
  │  • This builds the Pub/Sub topic (7-day buffer), the pull subscription,     │
  │    and the aggregated sink.                                                 │
  │  • LevelBlue starts pulling logs, and Milestone M13 is officially closed!   │
  └─────────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Plain-English Summary Cheatsheet

* **The Project:** We need MSXI to tell us their Central Logging Project ID.
* **The Sinks:** We configure the router sink to filter the 13 required security log types.
* **The Mailbox (Pub/Sub):** Holds the logs for 7 days so nothing is lost if LevelBlue's sensor goes offline.
* **The Handshake (WIF):** How GitHub and LevelBlue connect securely without risky password/key files.
* **The Automation (Terraform):** The tool that creates the Pub/Sub topic and sink in one command.
