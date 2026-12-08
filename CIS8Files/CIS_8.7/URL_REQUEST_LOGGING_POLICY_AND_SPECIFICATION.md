# Appraiso Enterprise Security Governance
## CIS Control 8: Audit Log Management — Safeguard 8.7: Collect URL Request Audit Logs

**Document ID:** POL-SEC-CIS-8.7  
**Version:** 1.0  
**Effective Date:** November 11, 2026  
**Classification:** Confidential — Internal & Auditor Access Only  
**Compliance Framework:** CIS Controls v8.1 (Safeguard 8.7, Implementation Group 2 - IG2), SOC 2 Type II (CC6.6, CC7.2), ISO 27001:2022 (Control 8.15), PCI DSS v4.0 (Req 10.2.1.3), OWASP Top 10:2021  
**Target Environments:**
* **DEV:** `newaiproject-510015`
* **NPD / UAT:** `smart-audit-engine-npd`
* **PROD:** `smart-audit-engine-prd`

---

## 1. Executive Summary & Purpose

CIS Safeguard 8.7 mandates that organizations **"Collect URL request audit logs. Example implementations include collections from web proxies, web application firewalls (WAF), or front-facing application servers."**

In web-facing software-as-a-service (SaaS) platforms like Appraiso, inbound Uniform Resource Locators (URLs) represent the front door of all application interactions. Every user transaction, browser request, external webhook, and API invocation begins with an HTTP/HTTPS URL request. Capturing, preserving, and analyzing URL audit logs enables security operations to detect application attacks (e.g., SQL injection, Cross-Site Scripting, directory traversal), identify automated vulnerability scanning, detect credential stuffing, and reconstruct user navigation during forensic investigations.

This policy defines the technical standards, data capture schemas, automated ingestion pipelines, and LevelBlue SIEM forwarding mechanisms required to satisfy CIS Safeguard 8.7 across all Appraiso GCP projects.

---

## 2. Scope & Applicability

This standard applies to all web and API ingress points within the Appraiso enterprise architecture, including:
1. **Google Cloud External Application Load Balancers (HTTPS)** routing public traffic to backend services.
2. **Google Cloud Armor Web Application Firewall (WAF)** security policies inspecting URL paths and query parameters.
3. **Google Cloud Run Services** (`appraiso-api`, frontend web UI, auth gateway) handling HTTP/HTTPS microservice requests.
4. **Internal Microservice Proxies & Serverless Ingress** handling internal service-to-service URL calls.
5. **LevelBlue SIEM Sensor (Pub/Sub Ingestion)** receiving aggregated URL request audit events for threat correlation.

---

## 3. URL Audit Log Forensic Data Attributes

In accordance with RFC 3986 (URI Generic Syntax) and CIS Controls v8.1, every inbound HTTP/HTTPS URL request logged by Appraiso must capture the following forensic attributes:

| Field | Source Parameter | Description | Security / Forensic Purpose |
| :--- | :--- | :--- | :--- |
| **Request URL** | `httpRequest.requestUrl` | Full URL path, scheme, domain, and query parameters | Identifies targeted endpoint, resource ID, or injection payload |
| **HTTP Method** | `httpRequest.requestMethod` | GET, POST, PUT, DELETE, PATCH, OPTIONS, HEAD | Identifies action intent (read vs modify vs delete) |
| **Source IP** | `httpRequest.remoteIp` | Public client IP address | Identifies geographical origin, threat actor, or VPN |
| **Response Code** | `httpRequest.status` | HTTP status code (200, 401, 403, 404, 500, etc.) | Indicates attack success, auth failure, or app error |
| **Timestamp** | `timestamp` | UTC ISO 8601 timestamp with microsecond accuracy | Establishes chronological sequence for forensic timelines |
| **User-Agent** | `httpRequest.userAgent` | Client browser, mobile app, or automated bot string | Detects scanner tools (e.g., Nikto, Burp, curl, python-requests) |
| **HTTP Referer** | `httpRequest.referer` | Referring web page or origin URI | Detects Cross-Site Request Forgery (CSRF) & phishing origins |
| **Payload Size** | `httpRequest.requestSize` / `responseSize` | Bytes received and bytes transmitted | Identifies volumetric exfiltration or buffer overflow attempts |
| **Latency** | `httpRequest.latency` | Server processing time in seconds | Detects Time-Based Blind SQLi or Denial of Service (DoS) |
| **WAF Outcome** | `jsonPayload.enforcedSecurityPolicy.outcome` | Cloud Armor decision (`ACCEPT`, `DENY`) | Proves WAF rule enforcement against OWASP attack vectors |
| **WAF Rule ID** | `jsonPayload.enforcedSecurityPolicy.priority` | Cloud Armor rule index triggered | Confirms specific protection rule triggered (e.g., SQLi rule 1000) |
| **Backend Target** | `resource.labels.backend_service_name` | Name of Cloud Run revision or backend instance group | Pinpoints targeted microservice component |

---

## 4. Architectural Ingestion Flow

Appraiso enforces an agentless, zero-overhead logging architecture utilizing native Google Cloud Platform infrastructure components:

```
[ Client Web Browser / API Consumer ]
                   │
                   ▼ (HTTPS Ingress)
┌────────────────────────────────────────────────────────┐
│     Google Cloud External Application Load Balancer    │
│  ├── Cloud Armor WAF (OWASP CRS v3.3 ModSecurity)       │
│  └── Backend Service (sampleRate = 1.0 / 100% logging) │
└────────────────────────────────────────────────────────┘
                   │
                   ├────────────────────────┐
                   │ (HTTP Proxy Request)   │ (Native Hypervisor Telemetry)
                   ▼                        ▼
┌─────────────────────────────────┐   ┌─────────────────────────────────┐
│     Google Cloud Run Services   │   │       Google Cloud Logging      │
│     (appraiso-api, web-ui)      │   │          (Log Router)           │
└─────────────────────────────────┘   └─────────────────────────────────┘
                   │                                    ▲
                   │ (HTTP Request Logs)                │
                   └────────────────────────────────────┘
                                                        │
                                                        ▼ (Sink: sk-appraiso-url-requests-to-siem)
                                      ┌─────────────────────────────────┐
                                      │   Cloud Pub/Sub Security Topic  │
                                      │  (siem-levelblue-audit-logs)    │
                                      └─────────────────────────────────┘
                                                        │
                                                        ▼
                                      ┌─────────────────────────────────┐
                                      │   MSXI LevelBlue SIEM Sensor    │
                                      │   (AlienVault OTX & OWASP Engine│
                                      └─────────────────────────────────┘
```

1. **Client Ingress:** Inbound requests reach the External Application Load Balancer protected by Cloud Armor WAF.
2. **WAF Evaluation & Logging:** Cloud Armor evaluates request headers, URI paths, and query parameters against pre-configured rules (OWASP Top 10 CRS). Both allowed (`ACCEPT`) and blocked (`DENY`) requests are logged.
3. **Backend Service Full Logging:** Load Balancer Backend Services are configured with `enable_logging = true` and `sample_rate = 1.0`, ensuring 100% of URL requests are logged without statistical dropping.
4. **Cloud Run Native Telemetry:** Containerized serverless services log structured `httpRequest` telemetry natively to Cloud Logging upon request completion.
5. **Log Router Aggregation:** A centralized Log Router Sink (`sk-appraiso-url-requests-to-siem`) extracts all URL request entries using structured filter queries.
6. **Pub/Sub Transport to SIEM:** Filtered logs stream in real-time to the LevelBlue Pub/Sub topic in `smart-audit-engine-prd`.
7. **SIEM Correlation & Threat Hunting:** LevelBlue ingests URL logs, matching them against known threat signatures, botnet patterns, and abnormal URI traversal strings.

---

## 5. Security & Threat Hunting Correlation Use Cases

The SIEM ingestion pipeline automatically parses URL audit logs against the following critical security detection rules:

### 5.1 SQL Injection (SQLi) Detection
* **Trigger:** Query parameters matching SQL keywords or comment indicators (`UNION`, `SELECT`, `OR 1=1`, `--`, `/*`, `XP_CMDSHELL`).
* **Cloud Armor CRS Rule:** `evaluatePreconfiguredExpr('sqli-v33-stable')`
* **Severity:** High / Critical.
* **Alert Action:** Automated block via Cloud Armor; incident ticket opened in LevelBlue.

### 5.2 Cross-Site Scripting (XSS) Detection
* **Trigger:** URL parameters containing HTML tags, JavaScript event handlers, or encoded script tags (`<script>`, `onerror=`, `onload=`, `javascript:`).
* **Cloud Armor CRS Rule:** `evaluatePreconfiguredExpr('xss-v33-stable')`
* **Severity:** High.
* **Alert Action:** Automated block via Cloud Armor; alert dispatched to Appraiso Security Operations.

### 5.3 Path Traversal & Local File Inclusion (LFI)
* **Trigger:** URL path containing `..%2f`, `../`, `%2e%2e`, `/etc/passwd`, `/windows/win.ini`.
* **Cloud Armor CRS Rule:** `evaluatePreconfiguredExpr('lfi-v33-stable')`
* **Severity:** Critical.
* **Alert Action:** Immediate connection drop; source IP temporarily quarantined.

### 5.4 Automated Vulnerability Scanners & Reconnaissance
* **Trigger:** User-Agent strings matching known vulnerability scanners (`Nikto`, `sqlmap`, `Nmap`, `Acunetix`, `Masscan`, `DirBuster`) or requests for sensitive admin endpoints (`/.env`, `/wp-admin`, `/phpmyadmin`, `/.git`).
* **Cloud Armor CRS Rule:** `evaluatePreconfiguredExpr('scannerdetection-v33-stable')`
* **Severity:** Medium.
* **Alert Action:** Logged and correlated; IP rate-limited if query frequency exceeds 100 requests/minute.

### 5.5 Credential Stuffing & Authentication Endpoint Brute-Force
* **Trigger:** More than 20 failed HTTP 401/403 status responses targeting `/v1/auth/login` or `/oauth/token` within a 60-second window from a single source IP.
* **Severity:** High.
* **Alert Action:** Security alert triggered in LevelBlue; automated IP throttle enabled.

---

## 6. Privacy & Sensitive Data Protection Standards (RFC 6749 & GDPR)

To prevent sensitive credentials, passwords, or personal health/financial data from entering audit logs via URLs:

1. **No Sensitive Data in Query Parameters:** Application developers are strictly forbidden from placing secrets, API keys, passwords, bearer tokens, or social security numbers in URL query strings. All sensitive parameters must be submitted within the encrypted HTTP POST/PUT request body.
2. **Token Masking:** Where authentication tokens appear in URLs (e.g., password reset tokens), Cloud Run and proxy logging configurations must mask the token string using regex replacement (e.g., `token=REDACTED`).
3. **Log Immutability:** URL logs routed to Cloud Storage buckets inherit 400-day Bucket Lock policies (CIS 8.3), preventing unauthorized tampering, alteration, or early deletion.

---

## 7. Compliance Verification & Annual Audit

In compliance with CIS Control 8:
1. **Automated Continuous Verification:** The PowerShell audit script `audit_url_request_logging.ps1` runs automatically during weekly compliance scans and generates auditor evidence registers (`CIS_8.7_URL_LOGGING_EVIDENCE.csv`).
2. **Log Retention:** URL request logs are stored for 400 days in immutable storage, satisfying SOC 2 Type II 365-day requirements.
3. **Annual Review:** This policy must be formally reviewed and signed off annually by the Lead Security Architect and CISO.
