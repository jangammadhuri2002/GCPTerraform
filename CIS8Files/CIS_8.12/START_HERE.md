# CIS Safeguard 8.12: Collect Service Provider Logs
## Master Cheat Sheet & Shared Responsibility Field Manual

> **CIS Controls v8.1:** Safeguard 8.12 (Implementation Group 3 - IG3)  
> **Target Environments:** `newaiproject-510015` (DEV), `smart-audit-engine-npd` (NPD), `smart-audit-engine-prd` (PROD)  
> **Status:** Active & Documented (Pending MSXI Clarity Confirmations)  
> **Primary SIEM Target:** MSXI LevelBlue SIEM Sensor via Cloud Pub/Sub & Direct Connectors

---

## 1. What is CIS 8.12 in Plain English?

CIS 8.12 mandates that organizations **"Collect service provider logs, where supported. Example implementations include collecting authentication and authorization events, data creation and disposal events, and user management events."**

### Real-World Analogy:
Suppose your company rents a secure office suite inside a commercial building. Your internal cameras and door locks cover your office (**CIS 8.2–8.9**). **CIS 8.12** makes sure you ALSO check the **building landlord's master key logs** (GCP Access Transparency & System Events), your **external badge vendor's logs** (Microsoft Entra ID & Identity Platform), and your **code vendor's logs** (GitHub & WIF STS exchanges)—so there are zero blind spots outside your own database.

---

## 2. Quick Links to Deliverables in this Folder

| Deliverable | Purpose | File Link |
| :--- | :--- | :--- |
| 💬 **MSXI Clarity Questions Guide** | Ready-to-send questions for MSXI (Entra ID, Access Transparency, GitHub) | [Read MSXI Clarity Guide](./MSXI_SERVICE_PROVIDER_CLARITY_GUIDE.md) |
| 📄 **Official Word Document** | Executive and auditor submittable document | [Download .docx](./Appraiso_CIS_8.12_Collect_Service_Provider_Logs.docx) |
| 🌐 **Printable HTML / PDF** | One-click browser printable compliance sheet | [View HTML](./Appraiso_CIS_8.12_Collect_Service_Provider_Logs.html) |
| 📋 **Enterprise Policy Standard** | Formal written governance & shared responsibility policy | [Read Policy](./SERVICE_PROVIDER_LOGGING_POLICY.md) |
| 📊 **Provider Inventory Matrix** | 7-stream service provider ownership & SIEM register | [View CSV Matrix](./SERVICE_PROVIDER_LOG_INVENTORY.csv) |
| 🏗️ **Terraform Infrastructure** | Log Router Sink for provider telemetry to SIEM Pub/Sub | [Terraform Code](./terraform/main.tf) |
| 🔍 **Live Audit Verifier** | 100% read-only verification & evidence exporter | [Audit Script](./scripts/audit_service_provider_logs.ps1) |
| 📑 **Live Evidence Register** | Auditor verification findings exported | [Evidence CSV](./CIS_8.12_SERVICE_PROVIDER_EVIDENCE.csv) |
| 📝 **Live Audit Report** | Formatted Markdown summary of live GCP checks | [Audit Report](./CIS_8.12_SERVICE_PROVIDER_AUDIT_REPORT.md) |

---

## 3. 1-Click Verification Command (Read-Only Auditor Check)

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.12\scripts\audit_service_provider_logs.ps1" -ProjectId "newaiproject-510015"
```

---

## 4. Auditor Interview FAQ (What to Say When Asked)

**Auditor Question:** *"How do you track actions taken by your external cloud vendor, identity provider, or CI/CD service?"*  
**Your Answer:**  
> *"Appraiso maintains a formal Service Provider Log Inventory mapping all external control planes. On Google Cloud, System Events and Access Transparency logs are natively captured by our immutable _Required bucket for 400 days and forwarded to our LevelBlue SIEM sink alongside Identity Platform MFA and STS Workload Identity Federation token exchange logs. For corporate Microsoft Entra ID SSO, MSXI IT ingests Sign-In and Audit logs directly into the LevelBlue USM platform under our documented shared-responsibility model."*
