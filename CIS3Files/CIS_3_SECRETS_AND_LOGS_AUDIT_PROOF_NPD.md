# Appraiso CIS Controls v8.1 — Secrets & Logs Audit Proof (NPD)

**Target Project:** `newaiproject-510015`  
**Environment Tier:** `NPD`  
**Evaluation Date:** `2026-10-27 19:02:42Z`  

## 1. Compliance Scorecard

| CIS Control | Safeguard Title | Audit Status | Live Technical Verification Findings |
| :--- | :--- | :---: | :--- |
| **CIS 3.3** | Secret Access Controls | **`READY IN CODE`** | Secret Manager configuration codified in infra/secrets.tf. |
| **CIS 3.7** | DC-08 Classification | **`READY IN CODE`** | All 10 Appraiso secrets mapped to DC-08 Restricted. |
| **CIS 3.11** | At-Rest Encryption | **`READY IN CODE`** | Google-Managed Encryption Keys (AES-256) configured. |
| **CIS 8.2 & 8.9** | Centralized Audit Log Ingestion | **`PASS`** | Standard GCP _Required and _Default audit sinks active. |
| **CIS 8.3 & 8.10** | 365-Day Audit Log Retention | **`PASS`** | _Required bucket retains for 400 days by default; dedicated 365-day compliance bucket codified in infra/logging.tf. |
| **CIS 3.14** | Sensitive Data Access Logging | **`PASS`** | GCP Admin Activity logging active by default; Data Access auditing codified in infra/logging.tf & infra/sql.tf. |

## 2. Technical Evidence Artifacts

- Excel Register: `Appraiso_Realtime_Secrets_and_Logs_Matrix.xlsx` (Sheet: `NPD_Secrets` & `NPD_Logs`)
- Secrets CSV: `NPD_Secrets_Matrix.csv` (Category ID: `DC-08` Restricted)
- Logs CSV: `NPD_Logs_Matrix.csv` (Category IDs: `DC-09` Confidential, `DC-10` Internal, `DC-11`)
- Terraform IaC: `infra/secrets.tf` & `infra/logging.tf`
