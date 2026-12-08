# CIS Safeguard 8.9: Centralized Audit Logging Architecture & Policy
## Enterprise Multi-Project Log Aggregation & SIEM Integration Specification (IG2)

| Document Metadata | Details |
| :--- | :--- |
| **Control ID** | CIS Safeguard 8.9 |
| **Safeguard Title** | Centralize Audit Logs |
| **Implementation Group** | IG2 (and IG3) |
| **Target Scope** | Appraiso Workload Projects: DEV (`newaiproject-510015`), UAT (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`) |
| **Central Destinations** | Central Security Logging Project (`appraiso-secops-central`), BigQuery Log Analytics, and MSXI LevelBlue SIEM |
| **Version & Date** | 1.0 — November 2026 |

---

## 1. Requirement & Auditor Objective

> **CIS Safeguard 8.9 Requirement:**  
> *"Centralize audit logs. Centralize audit logs across enterprise assets, where supported. Two common options: (1) on-premises or cloud-based Security Information and Event Management (SIEM) tool; (2) dedicated, centralized log management system."*

### Why Auditors Enforce This:
In modern multi-tier cloud environments, decentralized or siloed logging introduces severe security vulnerabilities:
* **Detection Blind Spots:** Attackers moving laterally between environments (e.g. from a compromised DEV runner to PROD database) go undetected if logs are isolated in separate project silos.
* **Tamper Risk:** If an attacker compromises a workload project with Owner permissions, they can delete local logs unless those logs were immediately streamed to a separate, isolated central security vault.
* **Forensic Inefficiency:** In the event of a security incident, SOC analysts cannot spend hours logging into multiple individual cloud accounts. A centralized query engine is mandatory.

---

## 2. Centralized Architecture Blueprint

Appraiso enforces a **Two-Tier Centralized Logging Architecture**:

```
  ┌────────────────────────┐      ┌────────────────────────┐      ┌────────────────────────┐
  │   APPRAISO DEV PROJECT │      │   APPRAISO UAT PROJECT │      │  APPRAISO PROD PROJECT │
  │  (newaiproject-510015) │      │(smart-audit-engine-npd)│      │(smart-audit-engine-prd)│
  └───────────┬────────────┘      └───────────┬────────────┘      └───────────┬────────────┘
              │                               │                               │
              │ (Aggregated Log Sink)         │ (Aggregated Log Sink)         │ (Aggregated Log Sink)
              └───────────────────────┬───────┴───────────────────────────────┘
                                      │
                                      ▼
             ┌─────────────────────────────────────────────────┐
             │       GCP LOG ROUTER CROSS-PROJECT ROUTING      │
             │           (13 High-Fidelity Filters)            │
             └────────────────────────┬────────────────────────┘
                                      │
                 ┌────────────────────┴────────────────────┐
                 │                                         │
                 ▼ (Approach A: Native GCP)                ▼ (Approach B: Enterprise SIEM)
  ┌─────────────────────────────────────────┐   ┌─────────────────────────────────────────┐
  │      CENTRAL SECURITY LOGGING PROJECT   │   │        MSXI LEVELBLUE SIEM TOPIC        │
  │        (projects/appraiso-secops)       │   │   (projects/msxi-secops/topics/logs)    │
  ├─────────────────────────────────────────┤   ├─────────────────────────────────────────┤
  │ • BigQuery Log Analytics                │   │ • Cloud Pub/Sub Buffer (7-day storage)  │
  │ • 400-Day Immutable GCS WORM Bucket     │   │ • LevelBlue GCP Sensor Pull Subscription│
  │ • Restricted SecOps IAM (Read-Only)     │   │ • AlienVault / USM Anywhere SOC Platform│
  └─────────────────────────────────────────┘   └─────────────────────────────────────────┘
```

---

## 3. The 13 High-Fidelity Log Filters (Signal vs. Noise)

To optimize SIEM ingestion costs and maximize threat detection fidelity, Appraiso configures exact log inclusion filters across 13 security domains:

```text
logName:"/logs/cloudaudit.googleapis.com%2Factivity"
OR logName:"/logs/cloudaudit.googleapis.com%2Fsystem_event"
OR logName:"/logs/cloudaudit.googleapis.com%2Fpolicy"
OR (logName:"/logs/cloudaudit.googleapis.com%2Fdata_access" AND (
    protoPayload.serviceName="storage.googleapis.com"
    OR protoPayload.serviceName="sqladmin.googleapis.com"
    OR protoPayload.serviceName="secretmanager.googleapis.com"
    OR protoPayload.serviceName="iam.googleapis.com"
    OR protoPayload.serviceName="aiplatform.googleapis.com"
    OR protoPayload.serviceName="run.googleapis.com"
    OR protoPayload.serviceName="pubsub.googleapis.com"
))
OR (resource.type="http_load_balancer" AND jsonPayload.enforcedSecurityPolicy.action="DENY")
OR protoPayload.methodName:"compute.firewalls"
```

---

## 4. Role Separation & Immutability (Least Privilege)

To prevent log tampering:
* **Workload Projects (DEV/UAT/PROD):** Applications and developers have zero read or delete access to the central log repository. They are only authorized to emit logs via the GCP Log Router service agent.
* **Central Security Project (`appraiso-secops`):** Managed exclusively by the Central Security Team. Workload developers cannot access this project.
* **Immutable Retention:** Central buckets enforce Object Retention Locks (`Bucket Lock`) for 400 days under SEC Rule 17a-4 / CIS 8.3 compliance.

---

## 5. Verification & Auditor Proof Procedure

To prove compliance to an external auditor:
1. Run the safe, read-only PowerShell verification script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.9\scripts\verify_centralized_logging.ps1"
   ```
2. The script checks:
   * Presence of active Log Router sinks (`gcloud logging sinks list`).
   * Valid central destinations (Pub/Sub topic, BigQuery dataset, or centralized Cloud Storage).
   * Exact inclusion filter syntax matching the 13 required security log categories.
