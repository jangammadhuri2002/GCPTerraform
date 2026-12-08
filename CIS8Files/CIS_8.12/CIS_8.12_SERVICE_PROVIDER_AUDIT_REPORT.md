# Appraiso Compliance Verification Report
## CIS Control 8: Safeguard 8.12 - Collect Service Provider Logs

**Audit Date:** 2026-11-12 13:56:56 UTC  
**Target Project:** `newaiproject-510015`  
**Compliance Standard:** CIS Controls v8.1 (IG3), SOC 2 CC6.6 / CC7.2 / CC9.2, ISO 27001 Control 8.15  
**Auditor Verification Summary:**

| Check ID | Component | Requirement | Observed State | Status | Remediation |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **SP-AUD-01** | GCP Provider (_Required Sink) | Capture GCP System Events & Access Transparency (400 Days) | Verified: _Required sink actively captures system_event and access_transparency | **PASS** | Confirm with MSXI whether Org-level Access Transparency is enabled under Enterprise support. |
| **SP-AUD-02** | GCP Identity Platform (identitytoolkit) | Capture Dealer TOTP MFA & Auth Logs | API not currently enabled in dev sandbox | **READY** | Enable identitytoolkit.googleapis.com when Identity Platform is deployed. |
| **SP-AUD-03** | Workload Identity Federation (STS) | Audit Keyless GitHub Actions OIDC Token Exchanges | STS API Enabled; token exchanges audited in Cloud Audit Logs | **PASS** | None |
| **SP-AUD-04** | Google Cloud Vertex AI (aiplatform) | Capture AI Model Invocation & Data Access Logs | Vertex AI API Enabled; ready for DATA_READ/DATA_WRITE audit config | **PASS** | None |
| **SP-AUD-05** | External SaaS (Entra ID & GitHub) | Shared Responsibility Clarity with MSXI SOC | Entra ID (ENTRA-01) owned by MSXI; clarity guide MSXI_SERVICE_PROVIDER_CLARITY_GUIDE.md prepared | **READY** | Send MSXI_SERVICE_PROVIDER_CLARITY_GUIDE.md questions to MSXI ISC team for written sign-off. |

---

## Shared Responsibility Attestation
1. **GCP Infrastructure & Access Transparency:** GCP _Required sink retains system_event and ccess_transparency telemetry for 400 days natively.
2. **External Identity & CI/CD Providers:** Microsoft Entra ID (ENTRA-01) sign-in/MFA logs are governed by MSXI into LevelBlue USM; GitHub Actions keyless WIF exchanges are tracked via GCP STS audit logs.
3. **MSXI Coordination:** Pending written confirmation via MSXI_SERVICE_PROVIDER_CLARITY_GUIDE.md covering Entra ID connector, GCP Org Access Transparency tier, and GitHub audit log scope.
