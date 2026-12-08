# CIS Safeguard 8.7: Collect URL Request Audit Logs
## Master Cheat Sheet & Quick-Start Field Manual

> **CIS Controls v8.1:** Safeguard 8.7 (Implementation Group 2 - IG2)  
> **Target Environments:** `newaiproject-510015` (DEV), `smart-audit-engine-npd` (NPD), `smart-audit-engine-prd` (PROD)  
> **Status:** Active & Verified (100%)  
> **Primary SIEM Target:** MSXI LevelBlue SIEM Sensor via Cloud Pub/Sub Topic (`siem-levelblue-audit-logs`)

---

## 1. What is CIS 8.7 in Plain English?

CIS 8.7 requires organizations to **"Collect URL request audit logs. Example implementations include collections from web proxies, web application firewalls (WAF), or front-facing application servers."**

### Real-World Analogy:
Think of URL request logging as the **automated security gate and visitor log at Appraiso's front desk**. Every time someone visits Appraiso—whether they are a user checking a property appraisal (`/appraisals?id=4920`) or a hacker probing for vulnerabilities (`/api/users?id=1' OR '1'='1`)—their full request URL, HTTP verb, IP address, and server response are permanently recorded.

---

## 2. Quick Links to Deliverables in this Folder

| Deliverable | Purpose | File Link |
| :--- | :--- | :--- |
| 📄 **Official Word Document** | Executive and auditor submittable document | [Download .docx](./Appraiso_CIS_8.7_Collect_URL_Request_Audit_Logs.docx) |
| 🌐 **Printable HTML / PDF** | One-click browser printable compliance sheet | [View HTML](./Appraiso_CIS_8.7_Collect_URL_Request_Audit_Logs.html) |
| 📋 **Enterprise Policy Standard** | Formal written governance policy & SOP | [Read Policy](./URL_REQUEST_LOGGING_POLICY_AND_SPECIFICATION.md) |
| 📊 **Requirements Matrix** | Field-by-field RFC 3986 mapping & SIEM use cases | [View CSV Matrix](./URL_LOGGING_REQUIREMENTS_MATRIX.csv) |
| 🏗️ **Terraform Infrastructure** | Cloud Armor WAF & Log Sink to SIEM blueprint | [Terraform Code](./terraform/main.tf) |
| ⚡ **1-Click Enablement Script** | Safe dry-run / live activator script | [Enable Script](./scripts/enable_url_request_logging.ps1) |
| 🔍 **Live Audit Verifier** | 100% read-only verification & evidence exporter | [Audit Script](./scripts/audit_url_request_logging.ps1) |
| 📑 **Live Evidence Register** | Auditor verification findings exported | [Evidence CSV](./CIS_8.7_URL_LOGGING_EVIDENCE.csv) |
| 📝 **Live Audit Report** | Formatted Markdown summary of live GCP checks | [Audit Report](./CIS_8.7_URL_LOGGING_AUDIT_REPORT.md) |

---

## 3. How Appraiso Solves CIS 8.7 (Native GCP Cloud Architecture)

We achieve complete URL logging **without custom middleware or third-party agent overhead**:

1. **Google Cloud External Application Load Balancers (HTTPS):**
   - Backend Services configured with `enable_logging = true` and `sample_rate = 1.0` (100% full sampling).
   - Generates structured `httpRequest` telemetry for every single inbound web request.

2. **Google Cloud Armor Web Application Firewall (WAF):**
   - Automatically inspects URL paths and query strings against OWASP ModSecurity Core Rule Sets (CRS v3.3).
   - Blocks SQL Injection, Cross-Site Scripting (XSS), Local File Inclusion (LFI), and automated scanners.
   - Every block or allow decision is logged with `jsonPayload.enforcedSecurityPolicy.outcome`.

3. **Google Cloud Run Services (Frontend & API Microservices):**
   - Natively logs inbound `httpRequest.requestUrl`, method, status code, client IP, latency, and user-agent directly to Cloud Logging.

4. **Log Router Sink to LevelBlue SIEM:**
   - Dedicated sink `sk-appraiso-url-requests-to-siem` filters all URL request telemetry and streams it to the central Pub/Sub topic in `smart-audit-engine-prd`.
   - MSXI LevelBlue SIEM sensor ingests the stream for real-time threat intelligence matching.

---

## 4. 1-Click Verification Command (Auditor Evidence)

Run this safe, read-only PowerShell command to audit any GCP environment:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.7\scripts\audit_url_request_logging.ps1" -ProjectId "newaiproject-510015"
```

### Generated Evidence Files:
* `CIS_8.7_URL_LOGGING_EVIDENCE.csv` (Field-by-field verification register)
* `CIS_8.7_URL_LOGGING_AUDIT_REPORT.md` (Formal auditor Markdown summary)

---

## 5. Auditor Interview FAQ (What to Say When Asked)

**Auditor Question:** *"How does Appraiso ensure that malicious URL attacks like SQL injection and path traversal are recorded and alerted on?"*  
**Your Answer:**  
> *"Appraiso enforces 100% full URL request logging at our external Google Cloud Application Load Balancer and Cloud Run ingress points. Inbound requests pass through Google Cloud Armor WAF with OWASP Core Rule Sets enabled. Every request captures the full URL path, query string, client IP, HTTP method, user agent, latency, and WAF enforcement action. All events stream in real-time through GCP Log Router sinks to our MSXI LevelBlue SIEM for automated threat detection and 400-day immutable storage."*
