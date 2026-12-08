# Appraiso Enterprise Security Governance
## CIS Control 8: Audit Log Management — Safeguard 8.12: Collect Service Provider Logs

**Document ID:** POL-SEC-CIS-8.12  
**Version:** 1.0  
**Effective Date:** November 12, 2026  
**Classification:** Confidential — Internal & Auditor Access Only  
**Compliance Framework:** CIS Controls v8.1 (Safeguard 8.12, Implementation Group 3 - IG3), SOC 2 Type II (CC6.6, CC7.2, CC9.2 Vendor Management), ISO 27001:2022 (Controls 8.15, 5.19), PCI DSS v4.0 (Req 10.2 & 12.8)  
**Target Environments:**
* **DEV:** `newaiproject-510015`
* **NPD / UAT:** `smart-audit-engine-npd`
* **PROD:** `smart-audit-engine-prd`

---

## 1. Executive Summary & Purpose

CIS Safeguard 8.12 mandates that organizations **"Collect service provider logs, where supported. Example implementations include collecting authentication and authorization events, data creation and disposal events, and user management events."**

In cloud-native software platforms like Appraiso, critical authentication, identity management, code deployment, AI inference, and infrastructure maintenance activities occur on **external or managed service provider platforms** (such as Google Cloud Platform infrastructure, Microsoft Entra ID, GitHub, Cloud Identity Platform, and Vertex AI). If an adversary compromises an external identity provider or CI/CD pipeline, or if cloud vendor support personnel access underlying host resources, those audit trails reside on the service provider's control plane—not inside Appraiso's application database.

This policy establishes the governance framework, technical collection pipelines, and shared responsibility boundaries with MSXI Information Security to ensure complete visibility across all service providers.

---

## 2. Scope & Covered Service Providers

This policy applies to all external IaaS, PaaS, SaaS, and Identity Providers integrated into Appraiso:

| Provider ID | Service Provider | Platform / Service | Log Categories Required | Collection Owner |
| :--- | :--- | :--- | :--- | :--- |
| **SP-01** | **Google Cloud Platform** | Cloud Host & Infrastructure | `cloudaudit.googleapis.com/system_event` (GCP-initiated infrastructure events) & `cloudaudit.googleapis.com/access_transparency` (Google engineer access) | **Appraiso** (GCP `_Required` + SIEM Sink) |
| **SP-02** | **GCP Identity Platform** | Dealership TOTP MFA & Auth | `identitytoolkit.googleapis.com` (Sign-in attempts, MFA enrollment/verification, password resets) | **Appraiso** (Cloud Logging -> SIEM Sink) |
| **SP-03** | **Microsoft Entra ID** (`ENTRA-01`) | Corporate & Dealership SSO | Microsoft Graph Sign-In Logs, Audit Logs, MFA challenges, Conditional Access decisions | **MSXI IT / SOC** (Direct Entra ID -> LevelBlue SIEM connector) |
| **SP-04** | **GitHub & WIF** (`WIF-01`) | Source Control & CI/CD | • Cloud side: `sts.googleapis.com` & `iamcredentials.googleapis.com` (WIF token exchanges)<br>• GitHub side: Repo pushes, branch protection edits, workflow runs | **Appraiso / Miracle** (GCP STS native; GitHub audit log connector) |
| **SP-05** | **Google Cloud Vertex AI** | AI Damage Analysis Models | `DATA_READ`, `DATA_WRITE` model invocations & training data access | **Appraiso** (GCP Data Access Audit Logs) |

---

## 3. Shared Responsibility Model (Appraiso vs. MSXI)

Because Appraiso operates inside the **MSXI Google Cloud Organization** and authenticates dealership/corporate identities against **MSXI's Microsoft Entra ID tenant**, service provider log collection follows a strict Shared Responsibility Matrix:

### 3.1 Appraiso Responsibilities (Environment Level)
1. **Identity Platform & Vertex AI Telemetry:** Enable Cloud Audit Data Access logs for `identitytoolkit.googleapis.com` and `aiplatform.googleapis.com` (Vertex AI) per project.
2. **Workload Identity Federation (WIF) Tracking:** Ensure `sts.googleapis.com` and `iamcredentials.googleapis.com` events from GitHub Actions (`appraiso-msxi-wif`) are exported to the central LevelBlue SIEM sink.
3. **System Event Forwarding:** Route `cloudaudit.googleapis.com/system_event` via Log Router Sinks to MSXI Pub/Sub.
4. **GitHub CI/CD Accountability:** Maintain GitHub workflow audit visibility and restrict repo push/merge permissions.

### 3.2 MSXI Organization & SOC Responsibilities
1. **Microsoft Entra ID (`ENTRA-01`):** MSXI owns the Entra ID tenant and integrates Sign-In & Audit logs directly into MSXI LevelBlue USM using the LevelBlue Entra ID AlienApp / Graph API connector.
2. **GCP Access Transparency (`access_transparency`):** Access Transparency is an **Organization-level** GCP feature (requiring Enterprise/Enhanced Support tier). MSXI Org Admins manage Org-level enablement, and once enabled, logs automatically route through `_Required` and aggregated sinks.

---

## 4. Technical Architecture & Filtering Standard

All GCP-hosted service provider logs are captured without custom middleware via a dedicated Log Router filter:

```text
logName:"cloudaudit.googleapis.com/system_event" OR
logName:"cloudaudit.googleapis.com/access_transparency" OR
logName:"identitytoolkit.googleapis.com" OR
protoPayload.serviceName="sts.googleapis.com" OR
protoPayload.serviceName="iamcredentials.googleapis.com" OR
protoPayload.serviceName="aiplatform.googleapis.com"
```

1. **Zero-Cost Immutable Baseline:** GCP's `_Required` logging bucket automatically captures `system_event` and `access_transparency` logs for **400 days** with zero tampering risk.
2. **SIEM Pub/Sub Streaming:** The sink `sk-appraiso-provider-logs-to-siem` forwards all matched provider events to the central MSXI LevelBlue Pub/Sub topic.
3. **Cross-Correlation in LevelBlue:** LevelBlue correlates an Entra ID login (`ENTRA-01`) with an Identity Platform MFA challenge (`SP-02`) and a subsequent GCP IAM or Vertex AI API call (`SP-01`/`SP-05`) within a unified timeline.

---

## 5. Compliance Verification & Annual Review

1. **Automated Verification:** Run `audit_service_provider_logs.ps1` to verify `_Required` sink retention, STS WIF telemetry, Identity Platform logging readiness, and Log Router sink filters.
2. **Vendor Review:** The `SERVICE_PROVIDER_LOG_INVENTORY.csv` register must be updated whenever Appraiso onboards a new third-party SaaS or AI API provider.
3. **Annual Sign-Off:** Reviewed annually by the Lead Security Architect and CISO.
