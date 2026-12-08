# Appraiso Enterprise Audit Log Management Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 8.1 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | POL-SEC-CIS-8.1 |
| **Version** | 1.0.0 |
| **Classification** | Internal Security Standard |
| **Effective Date** | November 6, 2026 |
| **Next Review Date** | November 6, 2027 (Annual Review Cadence) |
| **Document Owner** | Head of Cloud Security & Compliance |
| **Target Scope** | All GCP Projects (`newaiproject-510015`, NPD, QA, PROD), Cloud SQL, Storage, IAM, and Hybrid Assets |

---

## 1. Purpose & Objective

The purpose of this policy is to establish and maintain an enterprise-wide **Audit Log Management Process** in compliance with **CIS Critical Security Control 8 (Safeguard 8.1)**. 

This process ensures that security-relevant audit logs are:
1. **Collected** systematically across all cloud infrastructure, data stores, and application runtimes.
2. **Protected** against unauthorized alteration, tampering, and deletion.
3. **Reviewed** on defined recurring operational cadences to detect threats, unauthorized modifications, and anomalies.
4. **Retained** for required durations to satisfy regulatory, compliance, and legal hold mandates.
5. **Maintained** through mandatory annual reviews and change-triggered updates.

---

## 2. Scope & Target Assets

* **Vehicle Media Storage (GCS):** `gs://${PROJECT}-appraiso-evidence-${ENV}` (DC-01: high-res 360-spin exterior, interior, odometer & VIN photos), `appraiso-quarantine` (DC-12), `appraiso-audit-reports` (DC-09: signed PDF reports), and `tfstate` (DC-11).
* **Relational Appraisal Database:** Cloud SQL (Microsoft SQL Server on private VPC IP) storing `dbo.AppraisalJobs` (DC-04), `dbo.DealerUsers` (DC-02 PII), `dbo.Dealers` (DC-03), and `dbo.AIAnalysisDetails` (DC-07).
* **AI Vision & Vector Search:** Google Vertex AI (Gemini 1.5 Pro Multimodal) and Qdrant Vector DB on private VM (`qdrant-${ENV}-vm:6333`, DC-05).
* **Application Runtime:** Cloud Run Backend API (`appraiso-backend-api`, DC-10: PII-masked traces).
* **Secrets Management:** Google Secret Manager (`projects/${PROJECT}/secrets/appraiso-*`, DC-08).
* **Identity, Access & Federation:** Microsoft Entra ID (MSXI OIDC MFA for dealership and corporate users) and GCP Workload Identity Federation (`appraiso-msxi-wif`, `appraiso-deployer` SA).
* **Edge & Perimeter Security:** Cloud Armor WAF and Global HTTPS Load Balancer.

---

## 3. Roles and Responsibilities (Separation of Duties)

| Role | Responsibilities | Assigned Access Level |
| :--- | :--- | :--- |
| **SecOps / Security Lead** | • Owns and updates this logging policy.<br>• Conducts periodic log reviews and investigates alerts.<br>• Audits IAM permissions and admin activities.<br>• Signs off on annual policy reviews. | `roles/logging.viewer`<br>`roles/logging.privateLogViewer`<br>`roles/securityReviewer` |
| **Cloud Platform Engineers** | • Implements and maintains log sinks, router configs, and infrastructure.<br>• Ensures all newly provisioned services stream logs to central sinks.<br>• Configures Terraform logging baselines. | `roles/logging.configWriter` (via CI/CD Service Account)<br>`roles/viewer` (Console read) |
| **Database Administrators (DBAs)** | • Ensures Cloud SQL audit logging flags (`pgaudit`, general log) are enabled.<br>• Monitors database access logs and slow query anomalies. | `roles/cloudsql.viewer`<br>Database audit log viewer |
| **Software Developers** | • Implements structured JSON logging in application microservices.<br>• Ensures NO sensitive secrets, PII, or credentials are sent to log streams. | Application-level logger (NO cloud log admin access) |

---

## 4. Log Collection Standards

Every Appraiso production, QA, and NPD environment must collect the following categories of audit logs:

### 4.1 Admin Activity Audit Logs (Mandatory & Automated)
* **Status:** Permanently active by default across all GCP APIs.
* **Scope:** Captures all write operations, configuration modifications, resource provisioning, and privilege escalations.
* **Storage:** Ingested into the system `_Required` bucket and routed to central compliance storage.

### 4.2 Data Access Audit Logs (Sensitive Assets)
* **Scope:** Captures read operations on high-sensitivity data stores (Classified PII/Confidential Storage Buckets, Cloud SQL customer tables).
* **Configuration:** Enabled selectively per GCP service to balance visibility and storage cost. BigQuery data access is enabled by default.

### 4.3 Network & Security Events
* **Scope:** VPC Flow Logs on production subnets, Cloud Firewall rule evaluation logs, Cloud NAT gateway logs, and Cloud Armor WAF request logs.

### 4.4 System Events & Policy Denied Logs
* **Scope:** System events generated automatically by Google Cloud infrastructure and any IAM or VPC Service Controls policy denials.

## 5. Architectural Approach: Native GCP Centralized Security Model (Approach A)

Appraiso has formally adopted **Approach A (Native GCP Centralized Security Model)** to satisfy CIS Control 8:

1. **The Core Approach (Hub-and-Spoke Centralization):**
   * Workload projects (`newaiproject-510015`, NPD, QA, PROD) route all security audit streams via **Cloud Logging Router Sinks** into a dedicated, isolated **Central Security Project (`secops-logging`)**.
   * Workload developers have zero IAM permissions on the central SecOps logging project, ensuring absolute segregation of duties.
2. **The 3 Storage Tiers:**
   * **Tier 1 (Hot / Real-Time):** Google Cloud Logging `_Required` bucket (**400 Days Locked**, immutable) and `_Default` bucket (**30 Days** auto-purge).
   * **Tier 2 (Analytics & Threat Detection):** Partitioned BigQuery Audit Dataset serving as Appraiso's queryable SQL SIEM for real-time anomaly detection and SOC incident response.
   * **Tier 3 (Cold / Long-Term Archive):** Google Cloud Storage buckets configured with **Object Retention Lock (WORM)** for multi-year compliance preservation (up to 6 years / 2,190 days).
3. **Why Not an External Third-Party SIEM?**
   * CIS Controls are strictly vendor-neutral and do not mandate external SIEM tools (e.g. Splunk, Sentinel).
   * Google Cloud provides native planetary-scale auto-scaling (zero disk capacity limits) and tamper-proof hypervisor-level locking (`_Required` locked for 400 days) with zero 3rd-party license fees or cross-cloud egress costs.
4. **Future External SIEM Bridge (Hybrid Path):**
   * If corporate MSXI leadership mandates streaming to an enterprise-wide SIEM (e.g., Microsoft Sentinel or Splunk) in the future, the architecture includes a pre-designed Pub/Sub connector sink. It can be toggled without altering the underlying immutable GCP storage foundation.

---

## 6. Retention Requirements

| Log Classification | Minimum Active (Hot) Retention | Minimum Cold / Archive Retention | Primary Destination |
| :--- | :--- | :--- | :--- |
| **GCP Admin Activity Logs** | 400 Days | 365 Days | `_Required` Bucket + Centralized Sink |
| **Data Access Logs (Cloud SQL & GCS)** | 90 Days | 365 Days | Centralized Log Bucket / GCS Archive |
| **Network Flow & Firewall Logs** | 30 Days | 90 Days | `_Default` Bucket + Cloud Storage |
| **Application & Microservice Logs** | 30 Days | 90 Days | `_Default` Bucket |
| **Security Alerts & Incident Logs** | 365 Days | 7 Years (Legal Hold) | BigQuery + WORM Cloud Storage |

---

## 7. Review and Alerting Cadence

1. **Continuous Automated Alerting (Real-Time):**
   * Critical administrative events trigger immediate notifications via Log-Based Metrics and Cloud Monitoring (e.g. project ownership changes, firewall rule deletion, service account key creation).
2. **Weekly Operational Review:**
   * DevOps and SecOps leads review failed authentication attempts, privilege escalation spikes, and dormant account activities.
3. **Monthly Audit Log Verification:**
   * Verification of sink delivery health, bucket storage quotas, and log router metrics.
4. **Quarterly Compliance Sign-off:**
   * Formal review of access logs against authorized employee lists and offboarded personnel.

---

## 8. Annual Review and Change Management Mandate

In strict compliance with **CIS Safeguard 8.1**, this document and the associated Logging Requirements Matrix must be:
1. **Formally Reviewed Annually:** Evaluated every 12 months by the Head of Security and Platform Lead.
2. **Updated Upon Significant Enterprise Changes:** Including onboarding new cloud providers, introducing major database engines, major architecture refactoring, or regulatory shifts.
3. **Signed Off:** Recorded in the [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) with version bump, audit timestamp, and signers.

---

## 9. Enforcement & Exceptions

Non-compliance with this policy compromises audit trails and forensic incident response capabilities. 
* Any modification to log sinks, disabling of audit logs, or intentional bypassing of logging channels without an approved RFC (Request for Change) constitutes a severe security incident.
* Exceptions must be submitted in writing to the Security Lead and logged in the enterprise risk register.
