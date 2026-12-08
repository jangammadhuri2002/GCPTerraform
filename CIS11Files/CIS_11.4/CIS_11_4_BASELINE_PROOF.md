# CIS Safeguard 11.4 - Isolated Recovery Instance Proof & Baseline Report

- **Generated (UTC):** `2026-11-13T14:20:29Z`
- **Safeguard:** CIS Safeguard 11.4 (Establish and Maintain an Isolated Instance of Recovery Data - IG1)
- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)
- **Verification Summary:** PASS = **15** | FAIL = **0**
- **Auditor CSV Report:** [`CIS_11_4_AUDITOR_EVIDENCE.csv`](./CIS_11_4_AUDITOR_EVIDENCE.csv)

## Verified Auditor Proof Controls

| CIS Requirement | Category | Control Check | Source | Status | Proof Details |
| :--- | :--- | :--- | :--- | :---: | :--- |
| CIS 11.4 - Isolation Architecture | Policy & Architecture Standard | Dual-Layer Isolation (Vault + WORM Lock) Formally Defined | `APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md` | **PASS** | Policy mandates dedicated recovery vault with GCS Bucket Lock (WORM immutability). |
| CIS 11.4 - Isolated Access Profile | Policy & Architecture Standard | Production Runtime SA Denied Access to Vault | `APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md` | **PASS** | Isolated access profile strictly excludes live application runtime accounts. |
| CIS 11.4 - Architecture Scope | Policy & Architecture Standard | Qdrant Vector DB Formally Excluded / Paused in Migration | `APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md` | **PASS** | Legacy Qdrant VM explicitly noted as paused/excluded due to managed vector service evaluation. |
| CIS 11.4 - Annual Review | Governance Record | Annual Review & Sign-Off Record Present | `ANNUAL_REVIEW_RECORD.md` | **PASS** | Cycle 1 baseline ratified with 12-month review cadence. |
| CIS 11.4 - Isolation Inventory | Isolated Instance Matrix | Asset-by-Asset Isolated Destination & WORM Matrix | `ISOLATED_RECOVERY_INSTANCE_MATRIX.csv` | **PASS** | 7 total entries (6 critical assets mapped to isolated destinations; Qdrant paused). |
| CIS 11.4 - Auditor Deliverables | Documentation Package | Official Auditor Word Document (.docx) | `Appraiso_CIS_11.4_Isolated_Recovery_Instance.docx` | **PASS** | Present and non-empty |
| CIS 11.4 - Auditor Deliverables | Documentation Package | Printable HTML / PDF Report (.html) | `Appraiso_CIS_11.4_Isolated_Recovery_Instance.html` | **PASS** | Present and non-empty |
| CIS 11.4 - Auditor Deliverables | Documentation Package | Start Here Master Guide & Next Week Plan | `START_HERE.md` | **PASS** | Present and non-empty |
| CIS 11.4 - Database Protection | Existing Infra (Terraform) | Cloud SQL Accidental Deletion Protection Active | `infra/sql.tf` | **PASS** | deletion_protection enabled on Cloud SQL instance. |
| CIS 11.4 - Perimeter Lockdown | Existing Infra (Terraform) | GCS Public Access Prevention Enforced | `infra/storage.tf` | **PASS** | public_access_prevention = enforced on persistent buckets. |
| CIS 11.4 - Version Immutability | Existing Infra (Terraform) | GCS Object Versioning & 7-Day Soft Delete Active | `infra/storage.tf` | **PASS** | Object versioning + 604800s (7-day) soft-delete buffer active. |
| CIS 11.4 - Secret Immutability | Existing Infra (Terraform) | Secret Manager Multi-Region Auto Replication | `infra/secrets.tf` | **PASS** | Multi-region automatic replication with version history active. |
| CIS 11.4 - Day-1 IaC Templates | Method A Terraform | Isolated Recovery Vault Bucket Template (WORM Lockable) | `terraform/isolated_recovery_vault.tf` | **PASS** | Template present with CIS 11.4 isolation settings baked in. |
| CIS 11.4 - Day-1 IaC Templates | Method A Terraform | Isolated Access Profile IAM Template (Zero Runtime Access) | `terraform/isolated_access_profile_iam.tf` | **PASS** | Template present with CIS 11.4 isolation settings baked in. |
| CIS 11.4 - Day-1 IaC Templates | Method A Terraform | Cloud SQL Automated Export to Vault Template | `terraform/sql_isolated_export_storage.tf` | **PASS** | Template present with CIS 11.4 isolation settings baked in. |
