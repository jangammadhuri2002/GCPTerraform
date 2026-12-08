# CIS Safeguard 8.2: Live Audit Log Collection Specification
## Verification of Real-Time Log Collection Across Cloud Assets

| Specification Metadata | Value |
| :--- | :--- |
| **Control ID** | CIS Safeguard 8.2 |
| **Safeguard Title** | Collect Audit Logs |
| **Implementation Group** | IG1 (Foundational Cyber Hygiene) |
| **Asset Scope** | All Appraiso Cloud Projects, IAM, Storage, Cloud SQL, and Compute |
| **Verification Tool** | `CIS8Files/CIS_8.2/scripts/verify_live_log_collection.ps1` |

---

## 1. Requirement & Auditor Objective

> **CIS Safeguard 8.2 Requirement:**  
> *"Ensure that enterprise assets generate and collect audit logs. Log collection must be enabled on all cloud infrastructure, network components, and data stores to detect unauthorized behavior."*

### What the Auditor Checks:
1. Proof that logging is **active** (not disabled or suspended).
2. Proof that GCP Log Router sinks are properly delivering events to destination buckets.
3. Live evidence showing real administrative operations being captured with actor, timestamp, and method.

---

## 2. Google Cloud Platform Native Collection Mechanism

In Google Cloud, log collection operates across two native streams:

### 2.1 The `_Required` System Stream (Admin Activity)
* **Status:** Permanently active by default across all GCP APIs.
* **Filter Expression:**
  ```text
  LOG_ID("cloudaudit.googleapis.com/activity") OR 
  LOG_ID("cloudaudit.googleapis.com/system_event") OR 
  LOG_ID("cloudaudit.googleapis.com/access_transparency")
  ```
* **Destination:** `logging.googleapis.com/projects/<PROJECT_ID>/locations/global/buckets/_Required`
* **Coverage:** Captures 100% of IAM modifications, resource provisioning, database configuration changes, and bucket permission updates.

### 2.2 The `_Default` Operational Stream
* **Status:** Active by default.
* **Filter Expression:**
  ```text
  NOT LOG_ID("cloudaudit.googleapis.com/activity") AND 
  NOT LOG_ID("cloudaudit.googleapis.com/system_event") AND 
  NOT LOG_ID("cloudaudit.googleapis.com/access_transparency")
  ```
* **Destination:** `logging.googleapis.com/projects/<PROJECT_ID>/locations/global/buckets/_Default`
* **Coverage:** Captures Cloud SQL engine errors, Compute Engine status updates, and application stdout/stderr streams.

---

## 3. How to Execute the Read-Only Test Script in Your Live GCP Project

To test your live project (`newaiproject-510015` or any other GCP project) and generate auditor evidence, run:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.2\scripts\verify_live_log_collection.ps1" -ProjectId "newaiproject-510015"
```

### What This Safe Script Does:
1. **Zero-Risk Read-Only:** It runs `gcloud logging sinks list` and queries the 5 most recent Admin Activity events. It modifies **nothing**.
2. **Generates Auditor Proof:** Automatically exports:
   * `CIS8Files/CIS_8.2/CIS_8.2_LIVE_COLLECTION_EVIDENCE.csv` (Spreadsheet of live sinks and sample events).
   * `CIS8Files/CIS_8.2/CIS_8.2_LIVE_COLLECTION_AUDIT_REPORT.md` (Executive summary for compliance submission).
