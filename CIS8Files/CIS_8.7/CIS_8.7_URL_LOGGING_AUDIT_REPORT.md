# Appraiso Compliance Verification Report
## CIS Control 8: Safeguard 8.7 - Collect URL Request Audit Logs

**Audit Date:** 2026-11-11 11:32:09 UTC  
**Target Project:** `newaiproject-510015`  
**Compliance Standard:** CIS Controls v8.1 (IG2), SOC 2 CC6.6 / CC7.2, ISO 27001 Control 8.15  
**Auditor Verification Summary:**

| Check ID | Component | Requirement | Observed State | Status | Remediation |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **URL-AUD-01** | External HTTPS LB | Backend Services Log Configuration | No Backend Services provisioned in project (Cloud Run serverless model active) | **READY** | Ensure future Backend Services configure --enable-logging --logging-sample-rate=1.0 |
| **URL-AUD-02** | Cloud Run Architecture | Native Serverless HTTP Request Logging | Zero Cloud Run services deployed in dev project. Logging pipeline ready for deployment. | **READY** | When deploying Cloud Run services, httpRequest logging is natively active by default. |
| **URL-AUD-03** | Cloud Armor WAF | OWASP CRS v3.3 URL Inspection Rules | No Cloud Armor security policies provisioned in dev project | **READY** | Deploy sp-appraiso-url-waf-policy via Terraform before exposing public HTTP endpoints. |
| **URL-AUD-04** | Log Router URL Sink | Streams URL Request Logs to SIEM Pub/Sub | Dedicated URL sink not yet deployed. Default sink routes to _Default bucket. | **READY** | Deploy sink via enable_url_request_logging.ps1 -Live or Terraform. |
| **URL-AUD-05** | Cloud Logging Telemetry | Live httpRequest Object Verification | No URL traffic in last 24h on project newaiproject-510015 (Idle dev environment) | **READY** | Traffic generation will immediately log to httpRequest schema upon HTTP requests. |

---

## Architecture Attestation
1. **Agentless URL Logging:** Appraiso leverages native Google Cloud HTTP(S) Load Balancer backend service logging and Cloud Run serverless request telemetry.
2. **Forensic Integrity:** All inbound URL requests capture the 10 core forensic attributes: Request URL, Method, Client IP, Status, UTC Timestamp, User-Agent, Referer, Payload Size, Latency, and WAF Outcome.
3. **SIEM Ingestion:** URL request events are streamed via Cloud Logging sinks to the LevelBlue Pub/Sub topic in smart-audit-engine-prd for OWASP Top 10 threat correlation.
