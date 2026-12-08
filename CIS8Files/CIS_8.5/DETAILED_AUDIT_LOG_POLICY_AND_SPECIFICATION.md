# CIS Safeguard 8.5: Detailed Audit Logging Policy & Specification
## Enforcing the 7 Mandatory Audit Log Attributes Across Enterprise Assets (IG2)

| Document Metadata | Details |
| :--- | :--- |
| **Control ID** | CIS Safeguard 8.5 |
| **Safeguard Title** | Collect Detailed Audit Logs |
| **Implementation Group** | IG2 (and IG3) |
| **Target Scope** | Appraiso Workloads: DEV (`newaiproject-510015`), UAT (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`) |
| **Standardized Log Format** | Structured JSON / RFC 3339 UTC / Google Protocol Buffers (`protoPayload`) |
| **Version & Date** | 1.0 — November 2026 |

---

## 1. Requirement & Auditor Objective

> **CIS Safeguard 8.5 Requirement:**  
> *"Configure detailed audit logging for enterprise assets containing sensitive data. Detailed audit logs must include event timestamp, source addresses, destination addresses, source port, destination port, username, fully qualified domain names, or other relevant transaction or access details, where supported."*

### Why Auditors Enforce This:
A log that merely says *"An appraisal record was modified"* is **useless in a court of law or security investigation**.
An auditor demands the **"Complete Forensic Envelope"**:
* **WHO** did it? (Username / Authenticated Principal Email)
* **WHERE** did they come from? (Source IP / Client Port / User-Agent)
* **WHAT** system did they touch? (Destination Service / Resource URI)
* **WHEN** did it happen? (Standardized UTC Timestamp to the millisecond)
* **HOW** did they do it? (API Method / SQL Statement / HTTP Verb)
* **WHAT** was the outcome? (Success, Permission Denied, HTTP 403 / 500)

Without these detailed attributes, an organization cannot prove non-repudiation or conduct forensic root-cause analysis during a data breach.

---

## 2. The 7 Mandatory Audit Attributes & GCP Mapping

Appraiso configures all native cloud services, serverless runtimes, and databases to record the 7 mandatory attributes:

```
  ┌────────────────────────────────────────────────────────────────────────┐
  │                 THE 7 MANDATORY AUDIT ATTRIBUTES (CIS 8.5)             │
  ├────────────────────────────────────────────────────────────────────────┤
  │ 1. Event Timestamp    ──► protoPayload.timestamp (ISO 8601 UTC)        │
  │ 2. Source Address     ──► protoPayload.requestMetadata.callerIp        │
  │ 3. Destination Target ──► protoPayload.serviceName / resource.labels   │
  │ 4. Username / Actor   ──► protoPayload.authenticationInfo.principal    │
  │ 5. Action / Method    ──► protoPayload.methodName                      │
  │ 6. Outcome / Status   ──► protoPayload.status (Code & Error Message)   │
  │ 7. Client User-Agent  ──► protoPayload.requestMetadata.callerAgent     │
  └────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Component-by-Component Detailed Log Schema

### Scenario A: Google Cloud Audit Logs (Storage, Secrets, IAM, Vertex AI)
Google Cloud Audit Logs automatically encapsulate transactions in structured JSON (`protoPayload`):

```json
{
  "timestamp": "2026-11-10T14:15:30.120Z",
  "resource": {
    "type": "gcs_bucket",
    "labels": { "bucket_name": "appraiso-evidence-prd" }
  },
  "protoPayload": {
    "serviceName": "storage.googleapis.com",
    "methodName": "storage.objects.get",
    "authenticationInfo": {
      "principalEmail": "appraiser.john@dealership.com"
    },
    "requestMetadata": {
      "callerIp": "203.0.113.45",
      "callerSuppliedUserAgent": "Mozilla/5.0 (Windows NT 10.0; Win64) AppraisoApp/2.4"
    },
    "resourceName": "projects/_/buckets/appraiso-evidence-prd/objects/vin_1FA6P8CF5H5_inspection.pdf",
    "status": {}
  }
}
```

### Scenario B: Cloud Run Microservices (Appraiso Backend API)
All HTTP requests hitting Cloud Run APIs capture the `httpRequest` protocol buffer:
* **`httpRequest.remoteIp`:** Client / Dealer IP address.
* **`httpRequest.requestMethod`:** HTTP Verb (`GET`, `POST`, `PUT`, `DELETE`).
* **`httpRequest.requestUrl`:** Full URL with endpoint path (`/api/v1/appraisals/10492`).
* **`httpRequest.status`:** HTTP status code (`200 OK`, `401 Unauthorized`, `403 Forbidden`).
* **`httpRequest.userAgent`:** Client browser, OEM connector, or mobile app signature.
* **`jsonPayload.userId`:** Authenticated appraiser ID extracted from JWT token.

### Scenario C: Cloud SQL Managed Database (Appraisal DB)
Configured with Cloud SQL Audit Extension / SQL Server Audit:
* **Session Login:** Authenticated database user (`principalEmail` / `login_name`).
* **Client IP:** Client host IP address connecting to Cloud SQL Auth Proxy.
* **Statement:** Executed SQL statement (e.g., `UPDATE dbo.Appraisals SET Status = 'Approved'`).
### Scenario D: Cloud Run Jobs (Appraiso Batch Valuation Jobs)
When a Cloud Run Job executes, Google's control plane automatically logs the execution:
* **`resource.type="cloud_run_job"`:** Job name, execution ID, region.
* **`protoPayload.methodName:"RunJob"`:** Who triggered the job (`principalEmail`) and from where (`callerIp`).
* **Container Stdout:** Execution logs automatically ingested by Cloud Logging and routed via Log Sink.

---

## 4. Log Router Sink to SIEM Telemetry Pipeline

Appraiso configures dedicated GCP Log Router Sinks to aggregate and forward all detailed audit logs to the corporate SIEM (LevelBlue / Pub/Sub):

```
  ┌─────────────────────────────────┐
  │ GCP Workloads (Cloud Run, GCS)  │
  └────────────────┬────────────────┘
                   │ (Natively emits LogEntry with 7 attributes)
                   ▼
  ┌─────────────────────────────────┐
  │     GOOGLE CLOUD LOG ROUTER     │
  └────────────────┬────────────────┘
                   │ (Filtered by Sink: 'appraiso-detailed-audit-to-siem-sink')
                   ▼
  ┌─────────────────────────────────┐
  │      CLOUD PUB/SUB TOPIC        │ ──► LevelBlue GCP Sensor Pull Subscription
  │  projects/${PROJECT}/topics/... │     (MSXI AlienVault USM Anywhere)
  └─────────────────────────────────┘
```

---

## 5. Auditor Verification Procedure

Run the safe, read-only verification script:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.5\scripts\verify_detailed_audit_logs.ps1"
```
The script inspects live audit logs in the target project, validates each of the 7 mandatory fields, and outputs:
1. `CIS_8.5_DETAILED_LOGS_EVIDENCE.csv`
2. `CIS_8.5_DETAILED_LOGS_AUDIT_REPORT.md`
