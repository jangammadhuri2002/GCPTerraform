# GCP Admin Activity Audit Logs & Access Control Architecture
## CIS Safeguard 8.1 Technical Reference & Operational Guide

---

## 1. What Are GCP Admin Activity Logs?

In Google Cloud Platform (GCP), **Admin Activity audit logs** record all API calls or actions that modify the configuration or metadata of resources. 

### Key Characteristics:
* **Always Enabled:** You cannot turn off or disable Admin Activity logs. They are permanently active for every GCP service.
* **Cost:** **Free of charge** (Google does not charge for the ingestion or default storage of Admin Activity audit logs).
* **Default Storage:** Stored in the system-managed **`_Required`** log bucket.
* **Default Retention:** Retained for **400 days** by default.
* **Immutability:** The `_Required` log bucket is **Locked (`LOCKED: True`)** by Google Cloud. No user—not even a Project Owner (`roles/owner`) or Organization Administrator—can delete, alter, or truncate logs in `_Required`.

### Examples of Events Captured in Admin Activity Logs:
* Modifying IAM policy (`setIamPolicy`, granting or revoking roles).
* Creating, deleting, or altering Cloud SQL instances or databases.
* Modifying Cloud Storage bucket permissions, lifecycle rules, or public access prevention.
* Creating or deleting Compute instances, firewall rules, VPCs, or subnets.
* Creating or modifying Service Accounts or Service Account keys.

---

## 2. What Level of Access is Required? (IAM Matrix)

To implement proper security and satisfy CIS 8.1, access must adhere strictly to **Separation of Duties** and **Least Privilege**.

### 2.1 Viewing / Reading Admin Activity Logs

| Persona / Role | Recommended Predefined GCP Role | Exact Required Permissions | Scope / Purpose |
| :--- | :--- | :--- | :--- |
| **Security Auditor / Compliance Officer** | `roles/logging.viewer`<br>*(Logs Viewer)* | • `logging.logs.list`<br>• `logging.entries.list`<br>• `logging.logViews.access` | Read-only access to standard logs and Admin Activity logs in `_Required`. |
| **Lead Security Investigator** | `roles/logging.privateLogViewer`<br>*(Private Logs Viewer)* | • Above permissions +<br>• Access to sensitive Data Access & Payload logs | Required if viewing Data Access audit logs or restricted audit fields. |
| **Project Viewer (General)** | `roles/viewer` | Includes basic `logging.viewer` | Read-only access to view logs in Cloud Console. |

> [!IMPORTANT]
> **To access logs via Google Cloud Console**, users also need `resourcemanager.projects.get` to open the project interface.

---

### 2.2 Configuring Log Sinks & Exporting Logs (Router)

Exporting logs to external destinations (e.g. BigQuery, GCS, Splunk, Datadog) requires sink configuration:

| Action | Required Role | Required Permissions | Sink Writer Service Account Needs |
| :--- | :--- | :--- | :--- |
| **Project-level Sink** | `roles/logging.configWriter`<br>*(Logs Configuration Writer)* | • `logging.sinks.create`<br>• `logging.sinks.get`<br>• `logging.sinks.list`<br>• `logging.sinks.update` | Destination permissions (see Section 2.3) |
| **Folder-level Aggregated Sink** | `roles/logging.configWriter` on the Folder | Same as above, scoped to Folder | Destination permissions |
| **Organization-level Aggregated Sink** | `roles/logging.configWriter` on the Organization | Same as above, scoped to Organization | Destination permissions |

---

### 2.3 Destination Access for Sink Service Accounts

When you create a log sink in GCP, Cloud Logging automatically provisions a dedicated Service Account called the **Sink Writer Identity** (e.g. `serviceAccount:p123456789-987654@gcp-sa-logging.iam.gserviceaccount.com`). 

This Service Account must be granted write permissions on the target destination:

| Destination Target | Target Role Required on Destination | Why? |
| :--- | :--- | :--- |
| **Cloud Storage Bucket (GCS)** | `roles/storage.objectCreator` | Allows the sink to write log batches without allowing it to overwrite or delete existing logs. |
| **BigQuery Dataset** | `roles/bigquery.dataEditor` | Allows streaming log inserts into partitioned BigQuery audit tables. |
| **Pub/Sub Topic (SIEM forwarder)** | `roles/pubsub.publisher` | Allows publishing log events to Pub/Sub for ingestion into Splunk/Sentinel/Elastic. |
| **Central Security Log Bucket** | `roles/logging.bucketWriter` | Allows routing logs into an isolated security project's Cloud Logging bucket. |

---

### 2.4 Managing Log Buckets & Retention Settings

| Action | Required Role | Required Permissions | Caution |
| :--- | :--- | :--- | :--- |
| **Modify Retention on `_Default` or Custom Buckets** | `roles/logging.admin` | • `logging.buckets.update`<br>• `logging.buckets.create` | **DO NOT grant to developers or regular admins.** Only grant to the dedicated Cloud Security / Infrastructure Lead. |
| **Delete / Unlock Buckets** | `roles/logging.admin` | `logging.buckets.delete` | Note: The `_Required` bucket **cannot be deleted or unlocked** by design. |

---

## 3. How to Gather GCP Admin Activity Logs

There are **4 primary methods** to gather and inspect GCP Admin Activity logs depending on the operational requirement:

```
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                   GCP ADMIN ACTIVITY LOG GATHERING METHODS                  │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  METHOD 1: Interactive On-Demand Querying                                   │
  │  • Tools: gcloud CLI, PowerShell, Cloud Logging Explorer                    │
  │  • Best For: Incident triage, security audits, ad-hoc investigations        │
  │                                                                             │
  │  METHOD 2: Centralized SIEM Log Bucket (CIS 8.5)                            │
  │  • Tools: Cloud Logging Sink -> Central Security Project Log Bucket         │
  │  • Best For: Cross-project centralized log visibility with custom retention │
  │                                                                             │
  │  METHOD 3: Cold Long-Term Compliance Storage (CIS 8.10)                     │
  │  • Tools: Cloud Logging Sink -> Cloud Storage Bucket (WORM / Bucket Lock)   │
  │  • Best For: Multi-year regulatory compliance, tamper-proof audit trails     │
  │                                                                             │
  │  METHOD 4: Real-time Analytics & Anomaly Detection (CIS 8.11)               │
  │  • Tools: Cloud Logging Sink -> BigQuery Partitioned Dataset                │
  │  • Best For: SQL analysis, unauthorized privilege escalation alerts         │
  └─────────────────────────────────────────────────────────────────────────────┘
```

---

### Method 1: Interactive Querying via CLI & Scripts (Instant Access)

The filter query to target Admin Activity logs is:
```text
logName="projects/<PROJECT_ID>/logs/cloudaudit.googleapis.com%2Factivity"
```

#### A. Read Recent 10 Admin Changes with Principal & Action:
```bash
gcloud logging read 'logName="projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Factivity"' \
    --limit=10 \
    --format="table(timestamp, protoPayload.authenticationInfo.principalEmail, protoPayload.methodName, protoPayload.serviceName, protoPayload.status.message)"
```

#### B. Read IAM Privilege Changes in the Past 7 Days:
```bash
gcloud logging read 'logName="projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Factivity" AND protoPayload.methodName:"SetIamPolicy" AND timestamp >= "2026-10-30T00:00:00Z"' \
    --format="json(timestamp, protoPayload.authenticationInfo.principalEmail, protoPayload.resourceName, protoPayload.serviceData)"
```

---

### Method 2: Centralized Security Log Sink (CIS 8.5)

To centralize logs across multiple GCP projects into a single security operations project:

1. Create a centralized Log Bucket in the Security Project (e.g. `secops-audit-bucket`).
2. Create an aggregated or project sink in the workload project:
```bash
gcloud logging sinks create central-admin-activity-sink \
    logging.googleapis.com/projects/SECOPS_PROJECT_ID/locations/global/buckets/secops-audit-bucket \
    --log-filter='logName="projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Factivity"' \
    --project=PROJECT_ID
```
3. Grant the sink's writer identity the role `roles/logging.bucketWriter` on the SecOps project bucket.

---

### Method 3: Export to GCS for Long-Term WORM Compliance (CIS 8.10)

For multi-year retention and Write-Once-Read-Many (WORM) immutability:

1. Create a storage bucket with Bucket Lock (Object Retention):
```bash
gcloud storage buckets create gs://appraiso-compliance-audit-logs --location=US-CENTRAL1 --uniform-bucket-level-access
```
2. Create the Cloud Logging sink targeting the bucket:
```bash
gcloud logging sinks create gcs-admin-activity-export \
    storage.googleapis.com/appraiso-compliance-audit-logs \
    --log-filter='logName="projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Factivity"' \
    --project=PROJECT_ID
```
3. Grant the sink identity writer permission:
```bash
# Retrieve writer identity:
SINK_IDENTITY=$(gcloud logging sinks describe gcs-admin-activity-export --project=PROJECT_ID --format="value(writerIdentity)")

# Grant objectCreator on the bucket:
gcloud storage buckets add-iam-policy-binding gs://appraiso-compliance-audit-logs \
    --member="$SINK_IDENTITY" \
    --role="roles/storage.objectCreator"
```

---

### Method 4: Export to BigQuery for SQL-Based Auditing (CIS 8.11)

To allow SOC analysts and compliance engineers to run SQL queries over administrative actions:

1. Create a BigQuery dataset:
```bash
bq --location=US mk --dataset PROJECT_ID:audit_logs
```
2. Create a sink with partitioned tables:
```bash
gcloud logging sinks create bq-admin-activity-sink \
    bigquery.googleapis.com/projects/PROJECT_ID/datasets/audit_logs \
    --log-filter='logName="projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Factivity"' \
    --use-partitioned-tables \
    --project=PROJECT_ID
```
3. Grant BigQuery Data Editor to the sink identity:
```bash
SINK_IDENTITY=$(gcloud logging sinks describe bq-admin-activity-sink --project=PROJECT_ID --format="value(writerIdentity)")

gcloud projects add-iam-policy-binding PROJECT_ID \
    --member="$SINK_IDENTITY" \
    --role="roles/bigquery.dataEditor"
```

---

## 4. Anatomy of an Admin Activity Log Entry

Every Admin Activity log conforms to the `AuditLog` proto payload structure. The essential fields to inspect during an audit are:

```json
{
  "protoPayload": {
    "@type": "type.googleapis.com/google.cloud.audit.AuditLog",
    "status": {},
    "authenticationInfo": {
      "principalEmail": "admin.user@msxi.com",
      "authoritySelector": "...",
      "principalSubject": "user:admin.user@msxi.com"
    },
    "requestMetadata": {
      "callerIp": "203.0.113.195",
      "callerSuppliedUserAgent": "Mozilla/5.0... Google-API-Java-Client"
    },
    "serviceName": "storage.googleapis.com",
    "methodName": "storage.buckets.update",
    "resourceName": "projects/_/buckets/appraiso-prod-data",
    "serviceData": {
      "policyDelta": {
        "bindingDeltas": [
          {
            "action": "ADD",
            "role": "roles/storage.admin",
            "member": "user:contractor@external.com"
          }
        ]
      }
    }
  },
  "insertId": "1a2b3c4d5e6f",
  "resource": {
    "type": "gcs_bucket",
    "labels": {
      "bucket_name": "appraiso-prod-data",
      "project_id": "newaiproject-510015"
    }
  },
  "timestamp": "2026-11-06T12:00:00.000000Z",
  "severity": "NOTICE",
  "logName": "projects/newaiproject-510015/logs/cloudaudit.googleapis.com%2Factivity"
}
```

### Critical Fields Explained:
* **`protoPayload.authenticationInfo.principalEmail`**: **WHO** performed the action (User, Service Account, or Google system).
* **`protoPayload.methodName`**: **WHAT** API call was executed (e.g., `SetIamPolicy`, `compute.instances.delete`).
* **`protoPayload.resourceName`**: **WHICH** resource was modified.
* **`protoPayload.requestMetadata.callerIp`**: **WHERE** the request originated (IP address).
* **`timestamp`**: **WHEN** the action occurred (UTC format).
* **`protoPayload.status`**: Whether the action succeeded or failed (empty object `{}` indicates success; contains code and message if failed).
