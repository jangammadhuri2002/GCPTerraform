# Appraiso Enterprise Security Governance
## CIS Control 8: Audit Log Management — Safeguard 8.10: Retain Audit Logs

**Document ID:** POL-SEC-CIS-8.10  
**Version:** 1.0  
**Effective Date:** November 11, 2026  
**Classification:** Confidential — Internal & Auditor Access Only  
**Compliance Framework:** CIS Controls v8.1 (Safeguard 8.10, Implementation Group 3 - IG3), SOC 2 Type II (CC6.6, CC7.2), ISO 27001:2022 (Control 8.15), PCI DSS v4.0 (Req 10.5.1), HIPAA Security Rule (45 CFR § 164.312(b)), GDPR (Art 5(1)(e))  
**Target Environments:**
* **DEV:** `newaiproject-510015`
* **NPD / UAT:** `smart-audit-engine-npd`
* **PROD:** `smart-audit-engine-prd`

---

## 1. Executive Summary & Purpose

CIS Safeguard 8.10 mandates that organizations **"Retain audit logs across enterprise assets for a minimum of 90 days. Example implementations include retaining audit logs for a minimum of 90 days in a local logging service, and 1 year in a central logging system."**

Security breaches, advanced persistent threats (APTs), and sophisticated insider attacks frequently go undetected for months before initial discovery (industry average dwell time exceeds 200 days according to Ponemon and Mandiant research). If audit logs are discarded after 30 or 60 days, incident response teams cannot determine the initial compromise date, identify the root cause, establish the blast radius, or provide required notification to regulatory authorities and impacted customers.

Appraiso establishes a unified **400-Day Audit Log Retention Standard** across all enterprise environments. This exceeds the CIS 1-year (365-day) requirement by providing a **35-day operational safety buffer** that guarantees continuous compliance coverage across annual SOC 2 Type II and ISO 27001 audit windows.

---

## 2. Scope & Applicability

This standard applies to all 22 audit log data categories (DC-01 through DC-22) defined in Appraiso's master logging policy, spanning:
1. **Google Cloud Platform Infrastructure:** Cloud Audit Logs (Admin Activity, Data Access, System Events, Access Transparency).
2. **Serverless Applications & APIs:** Cloud Run request telemetry, container execution logs, and application error logs.
3. **Network & Perimeter Ingress:** Cloud Armor WAF decisions, HTTP(S) Load Balancer access logs, and Cloud DNS query logs.
4. **Data Persistence Services:** Cloud SQL audit logs, Firestore access events, and Cloud Storage access logs.
5. **Identity & Secrets:** Cloud IAM permission bindings, Secret Manager access events, and authentication audit streams.
6. **Central SIEM Ingestion:** MSXI LevelBlue SIEM event streams and long-term immutable archives.

---

## 3. Tiered Storage Lifecycle Standard (Cost & Performance Optimization)

To balance rapid incident response querying with cloud storage cost efficiency, Appraiso enforces a **four-stage automated lifecycle**:

```
[ Ingested Audit Event ]
           │
           ▼ (Days 0 to 30)
┌────────────────────────────────────────────────────────┐
│   HOT TIER: Google Cloud Logging & SIEM Live Buffer    │
│   • Storage: Cloud Logging (_Default & _Required)      │
│   • Purpose: Real-time alerting, dashboards, queries   │
│   • Cost: Standard Log Storage (Included/Low Cost)     │
└────────────────────────────────────────────────────────┘
           │
           ▼ (Day 31 Lifecycle Transition)
┌────────────────────────────────────────────────────────┐
│   WARM TIER: Google Cloud Storage (Nearline)           │
│   • Storage: gs://appraiso-audit-logs-archive-*        │
│   • Purpose: Active operational investigations (< 1hr) │
│   • Cost: ~$0.010 per GB/month                         │
└────────────────────────────────────────────────────────┘
           │
           ▼ (Day 91 Lifecycle Transition)
┌────────────────────────────────────────────────────────┐
│   COLD / ARCHIVE TIER: Immutable Bucket Lock (Archive) │
│   • Storage: GCS Coldline / Archive Tier               │
│   • Purpose: Regulatory compliance & forensic reserve  │
│   • Immutability: 400-Day Locked Retention Policy      │
│   • Cost: ~$0.0012 per GB/month                        │
└────────────────────────────────────────────────────────┘
           │
           ▼ (Day 401+ Lifecycle Expiration)
┌────────────────────────────────────────────────────────┐
│   SECURE DESTRUCTION: Automated Lifecycle Deletion     │
│   • Action: Automatic permanent purge (GCS Lifecycle)  │
│   • Purpose: GDPR/CCPA storage limitation compliance   │
│   • Prerequisite: Retention period expired & NO Legal  │
│     Hold active                                        │
└────────────────────────────────────────────────────────┘
```

### Tier Specifications:

| Tier | Retention Period | Storage Service | Retrieval SLA | Access Method | Cost / GB / Month |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Hot** | 0 – 30 Days | Google Cloud Logging + Pub/Sub buffer | Real-time (< 1 sec) | Cloud Console Log Explorer / LevelBlue SIEM | Standard |
| **Warm** | 31 – 90 Days | Cloud Storage (Nearline) | Fast (< 1 minute) | BigQuery federated queries / gsutil | ~$0.010 |
| **Cold** | 91 – 400 Days | Cloud Storage (Coldline/Archive) | Standard (< 5 hours) | Glacier/GCS restore to analysis bucket | ~$0.0012 |
| **Purge** | 401+ Days | Automated Deletion | N/A (Secure Purge) | Overwritten per NIST SP 800-88 | $0.00 |

---

## 4. Immutability & Retention Lock Governance

To ensure audit logs cannot be altered, overwritten, or deleted by any actor—including compromised administrators or malicious insider accounts—Appraiso enforces **Google Cloud Storage Bucket Lock (Retention Policy)**:

1. **Duration:** 34,560,000 seconds (400 days).
2. **Lock State:** Once locked (`is_locked = true`), the retention policy is **cryptographically irreversible**. Neither project owners, organization administrators, nor Google Cloud support can shorten the retention period or delete the bucket until the retention duration expires.
3. **No In-Place Overwrites:** Cloud Storage Object Versioning is enabled, ensuring any accidental re-upload generates a distinct immutable version.

---

## 5. Legal Hold Procedures & Litigation Governance

In the event of active litigation, regulatory inquiry, forensic security investigation, or law enforcement subpoena:

1. **Immediate Hold Placement:** Appraiso's Legal Counsel or Lead Security Architect can place an immediate **Legal Hold** on affected log buckets or object prefixes using `manage_legal_hold.ps1`:
   ```powershell
   manage_legal_hold.ps1 -BucketName "appraiso-audit-logs-archive-prd" -Action PlaceHold -Reason "Matter-2026-INV-001"
   ```
2. **Suspension of Automated Purge:** When a Legal Hold is active (`legal_hold = true`), Google Cloud Storage automatically suppresses the automated 401-day lifecycle deletion rule. Logs under legal hold are preserved indefinitely until the hold is formally released.
3. **Formal Release Protocol:** A legal hold can only be released upon dual authorization from the Chief Information Security Officer (CISO) and General Counsel. All hold placements and releases are themselves recorded in Cloud Audit Logs.

---

## 6. Data Minimization & Privacy Protection (GDPR Art 5)

While security compliance requires prolonged log retention, privacy regulations (GDPR, CCPA) require that personal data is not retained longer than necessary:
1. **Automated Deletion at Day 401:** Unless a Legal Hold is in effect, logs exceeding 400 days are automatically deleted by the GCS lifecycle engine. This eliminates compliance exposure under GDPR Article 5(1)(e) (Storage Limitation).
2. **No Unstructured PII in Logs:** Developers must ensure personally identifiable information (credit card numbers, national IDs, passwords) is never output into application logs.

---

## 7. Compliance Verification & Audit Testing

1. **Continuous Automated Audit:** The PowerShell verification script `audit_log_retention_compliance.ps1` runs weekly to verify bucket retention policy lock state, lifecycle transition rules, and object age distribution.
2. **Auditor Evidence Generation:** Outputs `CIS_8.10_RETENTION_EVIDENCE.csv` and `CIS_8.10_RETENTION_AUDIT_REPORT.md`.
3. **Annual Sign-Off:** This policy and retention schedule are formally reviewed and re-certified annually.
