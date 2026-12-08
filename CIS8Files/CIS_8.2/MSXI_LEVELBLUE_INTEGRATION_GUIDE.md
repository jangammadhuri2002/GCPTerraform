# MSXI LevelBlue GCP Sensor Integration Guide
## CIS Safeguard 8.2 & Milestone M13 Technical Architecture

| Document Metadata | Details |
| :--- | :--- |
| **Document Purpose** | Implementation Guide for MSXI LevelBlue SIEM Sensor Integration |
| **Applicable Controls** | **CIS 8.2 (Collect Audit Logs)**, CIS 8.5 (Detailed Audit Logs), CIS 8.9 (Centralization), CIS 8.11 (Log Reviews) |
| **Target Milestone** | Milestone M13 (v5 Delivery Checklist — Network and Host Detection & Centralized Log Forwarding) |
| **SIEM Platform** | LevelBlue USM Anywhere (Formerly AT&T Cybersecurity / AlienVault USM) |
| **Environment Scope** | Appraiso DEV (`newaiproject-510015`), UAT / NPD (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`) |

---

## 1. Executive Summary & Integration Architecture

MSXI Information Security Compliance (ISC) has designated **LevelBlue** as the enterprise SIEM. To achieve CIS v8.1 IG3 compliance and close Milestone M13, Appraiso environments must feed real-time security events into LevelBlue’s 24/7 Security Operations Center (SOC).

### How the Integration Operates (Pub/Sub Pull Model):
```
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 MSXI LEVELBLUE GCP SENSOR INTEGRATION PIPELINE              │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  APPRAISO PROJECTS (DEV, UAT, PROD)                                         │
  │  • Cloud Storage (DC-01 car photos), Cloud SQL (dbo.AppraisalJobs),         │
  │    Cloud Run API, Vertex AI, Secret Manager, WIF.                           │
  │                                                                             │
  │                                      │                                      │
  │                                      ▼                                      │
  │  AGGREGATED LOG SINK (Appraiso Folder or Project Level)                     │
  │  • Filters for the 13 required security log streams.                        │
  │                                                                             │
  │                                      │ (Export Destination)                 │
  │                                      ▼                                      │
  │  CENTRALIZED MSXI LOGGING PROJECT                                           │
  │  • Cloud Pub/Sub Topic: appraiso-levelblue-logs-topic                       │
  │  • Pull Subscription: appraiso-levelblue-pull-sub                           │
  │    (7-day message retention buffer, 600s ack deadline, dead-letter topic)   │
  │                                                                             │
  │                                      │ (Authenticated Pull)                 │
  │                                      ▼                                      │
  │  LEVELBLUE SENSOR (Compute VM or Cloud Sensor)                              │
  │  • Authenticates via dedicated Service Account (or WIF).                    │
  │  • Pulls log messages from subscription.                                    │
  │                                                                             │
  │                                      │ (Encrypted Outbound TCP 443)         │
  │                                      ▼                                      │
  │  LEVELBLUE USM PLATFORM & 24/7 SOC                                          │
  │  • Real-time correlation, threat detection, and CIS 8.11 incident alerting. │
  └─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. The 8 Mandatory Prerequisites Explained

### Prerequisite 1: Centralized Security Logging Project
* **Owner:** MSXI (Must reside within the MSXI GCP Organization; billing to MSXI, NOT Miracle).
* **Security:** Project deletion protection must be enabled. Miracle service accounts must NOT hold admin access.

### Prerequisite 2: Aggregated Log Sink
* **Location:** Appraiso Folder level (covering DEV, UAT, PROD).
* **Destination:** The Pub/Sub topic inside MSXI’s central logging project.
* **IAM:** The GCP-generated sink writer identity (`serviceAccount:p...-...@gcp-sa-logging.iam.gserviceaccount.com`) is granted `roles/pubsub.publisher` on the destination topic only.

### Prerequisite 3: Pub/Sub Topic and Pull Subscription
* **Topic Configuration:** Single topic receiving aggregated logs.
* **Subscription Type:** **Pull** (LevelBlue pulls events; Push model is NOT supported by LevelBlue).
* **Retention Buffer:** **7 Days minimum** (`message_retention_duration = "604800s"`) to preserve logs if the sensor is temporarily offline.
* **Ack Deadline:** **600 seconds minimum** to prevent log timeouts during volume bursts.
* **Dead-Letter Topic:** Required to prevent malformed or oversized log messages from blocking the ingestion stream.

### Prerequisite 4: LevelBlue Sensor Service Account
* **Identity:** Created inside the central logging project.
* **Permissions:** Granted `roles/pubsub.subscriber` on the pull subscription **only**.
* **Authentication:** Workload Identity Federation (preferred). If a JSON key file is unavoidable, it must be registered as an approved exception in the MSXI ISC Risk Register and stored in Secret Manager.

### Prerequisite 5: GCP APIs to Enable
* **Central Logging Project:** `pubsub.googleapis.com`, `logging.googleapis.com`, `cloudresourcemanager.googleapis.com`.
* **Appraiso Projects (DEV, UAT, PROD):** `logging.googleapis.com` + service-specific APIs (`storage.googleapis.com`, `sqladmin.googleapis.com`, `secretmanager.googleapis.com`, `aiplatform.googleapis.com`, `run.googleapis.com`).

### Prerequisite 6: Data Access Audit Log Enablement (CORE CIS 8.2 REQUIREMENT)
* Admin Activity logs are permanently active. However, **Data Access logs** (reading data, invoking APIs) must be explicitly enabled for:
  1. **Cloud SQL:** `DATA_READ`, `DATA_WRITE` (Database query logging)
  2. **Cloud Storage:** `DATA_READ`, `DATA_WRITE` (Evidence photo access)
  3. **Secret Manager:** `DATA_READ`, `DATA_WRITE` (Secret access)
  4. **Vertex AI:** `DATA_READ`, `DATA_WRITE` (AI vision workloads)
  5. **Cloud Run:** `DATA_READ` (Service invocation)
  6. **Pub/Sub:** `DATA_READ`, `DATA_WRITE`
  7. **Artifact Registry:** `DATA_READ`

### Prerequisite 7: Network Path for the Sensor
* **Outbound HTTPS (TCP 443):** Sensor VM needs outbound egress to `pubsub.googleapis.com` and LevelBlue USM endpoints.
* **Inbound:** **NO inbound ports open** from the internet or Appraiso projects (pure outbound pull model).

### Prerequisite 8: Organization Policy Compliance
* Verify that `constraints/gcp.resourceLocations` permits the central logging project region.
* Verify that `constraints/logging.logSinks` permits exporting to the central logging project.

---

## 3. The 13 Required Log Types (Exact LevelBlue Sink Filter)

The aggregated log sink must use this precise inclusion filter:

```text
logName:"cloudaudit.googleapis.com/activity" OR
logName:"cloudaudit.googleapis.com/data_access" OR
logName:"cloudaudit.googleapis.com/system_event" OR
logName:"cloudaudit.googleapis.com/policy" OR
logName:"compute.googleapis.com/vpc_flows" OR
logName:"compute.googleapis.com/firewall" OR
resource.type="http_load_balancer" OR
resource.type="cloud_run_revision" OR
resource.type="cloudsql_database" OR
logName:"identitytoolkit.googleapis.com" OR
logName:"securitycenter.googleapis.com/findings" OR
serviceName="secretmanager.googleapis.com" OR
(logName=~"syslog" OR logName=~"auth")
```

---

## 4. Information Questionnaire for MSXI (Before Deployment)

Before deploying the sink next week, copy and email this questionnaire to the MSXI ISC team:

```text
Subject: Appraiso CIS 8.2 / Milestone M13 — LevelBlue Integration Questionnaire

Dear MSXI Information Security Team,

To prepare the LevelBlue GCP Sensor integration for Appraiso (DEV, UAT, PROD) and close Milestone M13, please provide the following configuration details:

1. Centralized Logging Project ID:
   [Please provide the existing GCP Project ID or confirm billing account to create a new one]

2. Pub/Sub Topic Name:
   [Please provide existing topic name or confirm if Appraiso Terraform should create 'appraiso-levelblue-logs-topic']

3. LevelBlue Sensor Deployment Model:
   [ ] GCP-Hosted Compute Engine VM (Preferred: WIF authentication)
   [ ] Cloud-Hosted Sensor outside GCP (Requires ISC Key Exception)

4. LevelBlue USM Endpoints & IP Ranges:
   [Please provide published LevelBlue egress IPs for firewall allow-listing]

5. Test Ingestion Confirmation:
   [Who in the LevelBlue SOC will verify test-event receipt to issue the M13 sign-off certificate?]

Thank you,
Appraiso Cloud Security Engineering Team
```
