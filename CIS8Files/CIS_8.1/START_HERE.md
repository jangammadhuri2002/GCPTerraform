# CIS 8.1 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Audit Log Policy, Logging Matrix, and IAM Access

📄 **[📥 Official Auditor Submission Word Document (.docx)](./Appraiso_CIS_8.1_Audit_Log_Management_Process.docx)**  
🌐 **[🖨️ Printable HTML / PDF Report](./Appraiso_CIS_8.1_Audit_Log_Management_Process.html)** *(Press Ctrl+P to save as PDF)*

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.1 (Establish and Maintain an Audit Log Management Process)**, an auditor wants proof of three simple things:
1. **A Formal Written Policy:** A document defining what you log, where it goes, and how long it is kept.
2. **A Granular Matrix:** A breakdown for every service (Cloud SQL, Storage, IAM, Network) showing log sources and retention.
3. **An Annual Review Sign-Off:** Proof that every 12 months, security leadership reviews and signs off on this logging policy.

---

## 1.5. Appraiso's Chosen Log Handling Approach: Approach A (Native GCP Centralized Security Model)

When the auditor asks: *"What architecture/approach do you use to collect and store audit logs?"*
* **Our Formally Declared Approach:** **Native Google Cloud Centralized Model (Hub-and-Spoke)**.
* **How it works:** All workload projects (DEV: `newaiproject-510015`, NPD, QA, PROD) stream logs via Cloud Logging Router Sinks into a dedicated, isolated Central Security Project.
* **Why this approach?** Zero third-party license costs, planetary auto-scaling, and Google-enforced 400-day immutable bucket locking.
* **The 3 Storage Tiers:**
  1. **Tier 1 (Hot/Real-Time):** `_Required` bucket (400 Days Locked, free) + `_Default` bucket (30 Days).
  2. **Tier 2 (Analytics / Querying):** BigQuery Partitioned Dataset (acts as our queryable SQL SIEM).
  3. **Tier 3 (Cold Archive):** Google Cloud Storage with Object Retention Lock (WORM) for 6-year retention.
* **External SIEM Bridge:** If enterprise MSXI policy ever requires forwarding to an external corporate SIEM (e.g. Microsoft Sentinel or Splunk), we have a pre-designed Pub/Sub connector that activates without changing this underlying GCP foundation.

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which File Does What?

| What We Are Doing | What is the INPUT? (Source) | Where is it documented / defined? | What is the OUTPUT? (Auditor Deliverable) |
| :--- | :--- | :--- | :--- |
| **Enterprise Policy & SOP** | CIS Control 8 standards & Appraiso security goals | 📋 [`APPRAISO_AUDIT_LOG_MANAGEMENT_POLICY.md`](./APPRAISO_AUDIT_LOG_MANAGEMENT_POLICY.md) | Official Policy Document signed by CISO |
| **Asset-by-Asset Matrix** | Cloud services list (IAM, SQL, GCS, VPC) | 📊 [`LOGGING_REQUIREMENTS_MATRIX.csv`](./LOGGING_REQUIREMENTS_MATRIX.csv) | Full inventory of 17 services with retentions & review cadences |
| **IAM Access Control & Duties** | GCP IAM predefined roles (`logging.viewer` vs `admin`) | 📘 [`GCP_ADMIN_ACTIVITY_LOGS_AND_ACCESS_GUIDE.md`](./GCP_ADMIN_ACTIVITY_LOGS_AND_ACCESS_GUIDE.md) | Proof of least privilege & separation of duties |
| **Annual Audit Sign-Off** | Security Lead review record | 📝 [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) | Signed compliance certificate for auditors |

---

## 3. IAM Access Rules for CIS 8.1 (Auditor Favorite)

Auditors will check if developers can tamper with audit logs:
* **Developers & Cloud Admins:** Granted `roles/logging.viewer` (can read logs for troubleshooting, but **cannot delete or modify sinks**).
* **Logging Administrator:** `roles/logging.admin` is strictly reserved for the dedicated Cloud Security Lead or automated Terraform pipeline.
* **Immutability:** Google Cloud's `_Required` bucket is **`LOCKED: True`**, making Admin Activity logs physically undeletable for 400 days by anyone.
