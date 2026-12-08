# CIS Safeguard 8.2: Data Access Audit Log Specification
## Prerequisite 6 Implementation Guide for Appraiso Workloads

| Specification Metadata | Details |
| :--- | :--- |
| **Control ID** | CIS Safeguard 8.2 (Collect Audit Logs) & CIS 8.5 (Detailed Audit Logs) |
| **Requirement Source** | MSXI LevelBlue Prerequisites Brief — Prerequisite 6 |
| **Target Scope** | Appraiso Projects: DEV (`newaiproject-510015`), UAT (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`) |
| **Implementation Method** | Terraform (`google_project_iam_audit_config`) / PowerShell (`enable_data_access_logs.ps1`) |

---

## 1. Requirement & Rationale

In Google Cloud:
* **Admin Activity logs** are **always active** and record configuration modifications.
* **Data Access audit logs** record read operations, data queries, and API calls. They are **disabled by default** to minimize cost and log volume.

Under **CIS 8.2** and **MSXI Prerequisite 6**, Data Access logs must be explicitly enabled for the 7 core services supporting Appraiso to guarantee forensic visibility into customer data reads and API invocations.

---

## 2. The 7 Required Services & Log Configurations

| GCP Service | Service Identifier | Required Audit Log Types | Business Justification (Appraiso Context) |
| :--- | :--- | :--- | :--- |
| **Cloud Storage** | `storage.googleapis.com` | `DATA_READ`, `DATA_WRITE` | Tracks every read/download of vehicle 360-spin damage photos and VIN media in `gs://${PROJECT}-appraiso-evidence-${ENV}` (`DC-01`). |
| **Cloud SQL** | `sqladmin.googleapis.com` | `DATA_READ`, `DATA_WRITE` | Tracks queries and modifications against `dbo.AppraisalJobs` (`DC-04`) and dealership inspector PII in `dbo.DealerUsers` (`DC-02`). |
| **Secret Manager** | `secretmanager.googleapis.com` | `DATA_READ`, `DATA_WRITE` | Tracks payload access to database credentials, API tokens, and JWT signing keys (`DC-08`). |
| **Vertex AI** | `aiplatform.googleapis.com` | `DATA_READ`, `DATA_WRITE` | Tracks multimodal vision inference calls (Gemini 1.5 Pro) analyzing vehicle damage photos. |
| **Cloud Run** | `run.googleapis.com` | `DATA_READ` | Captures authenticated HTTP requests and invocations to `appraiso-backend-api` (`DC-10`). |
| **Cloud Pub/Sub** | `pubsub.googleapis.com` | `DATA_READ`, `DATA_WRITE` | Verifies message delivery and prevents log-dropping between the Appraiso sink and LevelBlue. |
| **Artifact Registry** | `artifactregistry.googleapis.com` | `DATA_READ` | Tracks container image pulls to detect unauthorized container tampering. |

---

## 3. How to Enable via Terraform (Infrastructure-as-Code)

Add the following configuration to your Terraform deployment:

```hcl
resource "google_project_iam_audit_config" "appraiso_audit_configs" {
  for_each = toset([
    "storage.googleapis.com",
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com",
    "aiplatform.googleapis.com",
    "pubsub.googleapis.com",
  ])

  project = var.project_id
  service = each.value

  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

resource "google_project_iam_audit_config" "appraiso_read_only_configs" {
  for_each = toset([
    "run.googleapis.com",
    "artifactregistry.googleapis.com"
  ])

  project = var.project_id
  service = each.value

  audit_log_config {
    log_type = "DATA_READ"
  }
}
```

---

## 4. How to Enable via 1-Click PowerShell Script (Next Week)

When you receive live project access next week, you can activate all 7 Data Access audit logs in 5 seconds using:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.2\scripts\enable_data_access_logs.ps1" -ProjectId "newaiproject-510015"
```

* It reads the current IAM policy.
* It safely merges the 7 required `auditConfigs`.
* It updates the project without modifying any existing permissions or roles.
