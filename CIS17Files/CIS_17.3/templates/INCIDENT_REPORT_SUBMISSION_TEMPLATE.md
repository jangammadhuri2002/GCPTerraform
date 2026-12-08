# Appraiso Security Incident Report Submission Template
## Reference: POL-SEC-CIS-17.3 | CIS Controls v8 — Safeguard 17.3 (IG1)

> **Instructions for Workforce Members:**  
> If you observe or suspect any security anomaly, unauthorized access, data exposure, credential leak, or infrastructure disruption, complete this form and submit it **immediately** via:  
> - **Primary Channel:** Post in Microsoft Teams Channel **`#appraiso-cloud-incidents`** tagging `@Incident-Commander`  
> - **Email Channel:** Send to **`security@appraiso.msxi.com`** with subject line `[SECURITY INCIDENT] - <Brief Summary>`  
> - **Emergency Hotline:** Call the on-call Incident Commander if primary systems are unavailable.  
> 
> *Remember: False positives are completely acceptable. There is never any penalty for reporting an anomaly in good faith.*

---

## 1. Incident Overview

| Field | Reporter Response |
| :--- | :--- |
| **Date & Time of Discovery (UTC)** | `YYYY-MM-DD HH:MM UTC` |
| **Reporter Role / Title** | *(e.g., Software Engineer, DevOps Engineer, Dealer Support Lead)* |
| **Reporting Department** | *(e.g., Cloud Platform Team, Frontend Dev, Client Operations)* |
| **Incident Type / Category** | *(e.g., Unauthorized IAM Key, Cloud SQL Anomaly, Firebase Brute Force)* |
| **Initial Estimated Severity** | `[ ] Critical (Tier 1)` / `[ ] High (Tier 2)` / `[ ] Medium (Tier 3)` / `[ ] Unsure` |
| **Incident Title / Brief Summary** | *(e.g., Suspected leaked service account key on public GitHub gist)* |

---

## 2. In-Scope Appraiso Affected Systems & Workloads Involved

Check all affected systems that appear to be impacted or involved:
- [ ] **Google Cloud IAM / Console:** Unauthorized login, anomalous API access, unknown service account
- [ ] **Cloud SQL Database:** Unusual query spike, bulk data export, `dbo.DealerUsers` access anomaly
- [ ] **Cloud Storage (GCS):** Bulk deletion of appraisal media, public bucket permission change
- [ ] **Cloud Run (`appraiso-backend-api`):** API crash loop, high rate of 5xx errors, abnormal latency
- [ ] **GitHub CI/CD / WIF:** Workload Identity Federation token misuse, unauthorized workflow edit
- [ ] **Secret Manager:** API key, DB password, or Mailgun secret accessed from unexpected IP
- [ ] **Firebase Authentication:** Massive failed logins (>50/min), credential stuffing, token forgery
- [ ] **Qdrant Vector DB:** VM CPU spike, strange outbound network connections, SSH anomaly
- [ ] **Dealership Data / PII:** Customer names, phone numbers, vehicle valuation records exposed

---

## 3. Incident Description & Observed Indicators

### 3.1 What happened? Describe what you observed:
```text
[Provide a clear narrative of what you saw, what led to the discovery, and what looks abnormal.]
```

### 3.2 Observed Technical Indicators:
- **IP Address(es) involved (if known):** `[e.g., 198.51.100.24]`
- **User Principal / Service Account involved:** `[e.g., unknown-deployer@...]`
- **Error Messages or Log Snippets:**
```text
[Paste relevant log lines, HTTP response codes, or error text here]
```

---

## 4. Immediate Containment Actions Taken (If Any)

Did you take any immediate actions before filing this report?
- [ ] No action taken (preserved state for forensics)
- [ ] Password / token rotated
- [ ] Service or container restarted
- [ ] IP / account temporarily blocked
- [ ] Other (describe below):
```text
[Describe any steps taken so the Incident Commander knows what changed]
```

---

## 5. Intake & Triage (To Be Completed by Incident Commander)

| Field | Incident Commander Log |
| :--- | :--- |
| **Incident Tracking ID** | `INC-2026-XXXX` |
| **Intake Acknowledged At** | `YYYY-MM-DD HH:MM UTC` (< 15 min SLA) |
| **Assigned Incident Commander** | Head of Cloud Security |
| **Confirmed Severity Tier** | `[ ] Tier 1 (Critical)` / `[ ] Tier 2 (High)` / `[ ] Tier 3 (Medium)` |
| **Statutory Escalation Required?** | `[ ] CERT-In (<6h)` / `[ ] GDPR/DPDP (<72h)` / `[ ] None` |
| **Next Action / Playbook** | *(e.g., Revoke IAM key, isolate VPC, deploy clean container)* |
