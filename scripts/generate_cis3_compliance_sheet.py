import os
import json
import csv
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

# Load raw extracted CIS 3 data
with open('cis3_raw.json', 'r', encoding='utf-8') as f:
    raw_data = json.load(f)

# Define comprehensive, meticulous implementation details for each CIS 3 control
compliance_mappings = {
    "3.1": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "GCS evidence media (DC-01) and quarantine uploads (DC-12) are fully classified in "
            "gs://newaiproject-510015-appraiso-evidence-dev and gs://newaiproject-510015-appraiso-quarantine-dev. "
            "Documented data owner, system of record, residency (us-central1), encryption (Google-Managed AES-256), "
            "retention (365 days post-transaction / 30-day quarantine purge), and disposal. Live bucket configuration "
            "gathered and verified via Google Cloud SDK."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Data management classification matrix created for all 13 Cloud SQL tables across 7 Appraiso Data Classes "
            "(DC-02 Dealer/User PII, DC-03 Dealer Info, DC-04 Audit Appraisal Records, DC-08 Config, DC-09 Rules, "
            "DC-10 Reports, DC-11 Audit Logs) in CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv. Mapped retention min/max, "
            "owner, residency, disposal method, and encryption. Ready for MSXI approval before PROD deployment. "
            "Live instance creation deferred (enable_sql_instance = false) to prevent $300+/month licensing costs on dev."
        ),
        "proof_references": (
            "CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv; "
            "CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv; "
            "docs/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.2": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Data inventory established and verified across live buckets: gs://newaiproject-510015-appraiso-evidence-dev "
            "(primary evidence store) and gs://newaiproject-510015-appraiso-quarantine-dev (untrusted uploads). "
            "Google Cloud Sensitive Data Protection (DLP) profiling configuration 'appraiso-gcs-profiling' deployed live "
            "in us-central1 to discover, catalog, and inventory sensitive PII across storage assets."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Comprehensive data dictionary and inventory documented across all 13 core tables: Users, Dealerships, Audits, "
            "AuditSections, AuditItems, Evidence, AuditComments, AuditHistory, DealerPrograms, Reports, Rules, SystemSettings, "
            "and AppraisoAuditEvents. Documented in CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv with data tier, primary keys, "
            "and column-level PII attributes. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv; "
            "CIS_3_SDP_PROFILING_EVIDENCE.csv; "
            "CIS3Files/CIS_3_Storage_Evidence_20261027_172423.csv; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.3": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Public Access Prevention (PAP = enforced) and Uniform Bucket-Level Access (UBLA = true) verified on live buckets. "
            "Zero allUsers or allAuthenticatedUsers exist. Created environment-specific runtime Service Account "
            "appraiso-backend-dev@newaiproject-510015.iam.gserviceaccount.com bound strictly to fine-grained object roles "
            "(roles/storage.objectViewer, roles/storage.objectCreator). Project-wide storage admin privileges are 0."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Configured in infra/sql.tf: Private IP only (ipv4_enabled = false, private_network = var.vpc_network_id) with 0 "
            "public IP exposure. Database credentials auto-generated and stored in Google Secret Manager "
            "(google_secret_manager_secret.db_credentials). Runtime SA granted roles/secretmanager.secretAccessor only. "
            "Security flags 'cross db ownership chaining = off' and 'contained database authentication = off' enforced in code. "
            "Live DB instance deferred per safety."
        ),
        "proof_references": (
            "ITEM_2_RUNTIME_IAM_PROOF.txt; "
            "infra/storage.tf; "
            "infra/sql.tf; "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.4": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Live GCS Object Lifecycle Management rules configured and active: newaiproject-510015-appraiso-evidence-dev "
            "enforces 365-day retention post-transaction completion (daysSinceCustomTime = 365) and 30-day noncurrent version "
            "cleanup (numNewerVersions = 2, daysSinceNoncurrentTime = 30). newaiproject-510015-appraiso-quarantine-dev enforces "
            "30-day purge (age = 30). 7-day soft-delete retention (604800s) active. Bucket Lock unlocked pending MSXI legal approval."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Configured in infra/sql.tf: Automated daily backups with 30-day retention (retained_backups = 30) and 7-day "
            "Point-in-Time Recovery (point_in_time_recovery_enabled = true). Deletion protection enabled. Stored procedure "
            "dbo.sp_Appraiso_Data_Disposal_Routine scripted in scripts/sp_Appraiso_Data_Disposal_Routine.sql to enforce "
            "6-year audit appraisal retention upon MSXI sign-off. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "docs/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md; "
            "scripts/sp_Appraiso_Data_Disposal_Routine.sql; "
            "infra/sql.tf; "
            "CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.5": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Live lifecycle rules automatically delete expired files: 30-day purge on quarantine bucket and 30-day noncurrent "
            "version cleanup on evidence bucket. Soft-delete holds deleted items for 7 days before irreversible physical wiping "
            "by Google Cloud infrastructure. No reliance on crypto-shredding / key destruction (standard GMEK lifecycle)."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Automated disposal stored procedure dbo.sp_Appraiso_Data_Disposal_Routine created in scripts/sp_Appraiso_Data_Disposal_Routine.sql. "
            "Executes hard cascading deletion of audit records (Audits, AuditSections, AuditItems, Evidence) past 6-year retention, "
            "and GDPR Article 17 SHA-256 anonymization of inactive user PII. All disposal actions write to immutable dbo.AppraisoAuditEvents. "
            "Live DB instance deferred per safety."
        ),
        "proof_references": (
            "scripts/sp_Appraiso_Data_Disposal_Routine.sql; "
            "CIS3Files/CIS_3_4_DATA_DISPOSAL_POLICY_REPORT.txt; "
            "CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.6": {
        "gcs_status": "NOT APPLICABLE TO GCS INFRASTRUCTURE (MSXI Corporate MDM Responsibility)",
        "gcs_details": (
            "Cloud Storage is cloud-hosted object storage infrastructure. End-user laptops, tablets, and mobile inspection devices "
            "are governed by MSXI Enterprise Endpoint Management (Microsoft Intune) with BitLocker full-disk encryption. Browser uploads "
            "to GCS use direct signed memory streams without creating persistent local unencrypted media caches."
        ),
        "sql_status": "NOT APPLICABLE TO CLOUD SQL INFRASTRUCTURE (MSXI Corporate MDM Responsibility)",
        "sql_details": (
            "Cloud SQL operates inside a private VPC with no direct workstation connectivity. DBA and developer management endpoints "
            "connecting via IAP/bastion are managed under MSXI corporate MDM policies enforcing full-disk endpoint encryption."
        ),
        "proof_references": (
            "otherfiles/appraisocisdocument.xlsx (Sheet 3 Component Mapping: MSXI managed end-user devices); "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt"
        )
    },
    "3.7": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Classification schema established for Cloud Storage: DC-01 (Appraisal Evidence Media - Confidential/Internal) and "
            "DC-12 (Quarantine Uploads - Restricted/Untrusted). Sensitive Data Protection inspect template "
            "appraiso-pii-inspection-template-dev configured for 8 sensitive detector types (EMAIL, PERSON, PHONE, ADDRESS, "
            "DRIVERS_LICENSE, SSN, CREDIT_CARD, VIN) to validate data classification."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Formal 4-tier classification taxonomy (Public, Internal, Confidential, Restricted) mapped to all 13 Cloud SQL tables "
            "in CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv. Defined specific handling controls for encryption, access, "
            "retention, and logging per data class. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv; "
            "CIS_3_SDP_PROFILING_EVIDENCE.csv; "
            "CIS3Files/CIS_3_4_DATA_DISPOSAL_BY_CLASS_MATRIX.csv; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.8": {
        "gcs_status": "DONE (100% Documented & Tested)",
        "gcs_details": (
            "GCS data flows documented in Appraiso STRIDE architecture: 1) Browser Client -> Direct Signed Upload -> "
            "gs://newaiproject-510015-appraiso-evidence-dev via HTTPS TLS 1.3; 2) Cloud Run Backend -> GCS read/write via IAM-authenticated "
            "private Google APIs; 3) Sensitive Data Protection Service Agent -> GCS read via roles/storage.objectViewer. No plaintext flows."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Cloud SQL data flows defined in infra/sql.tf and architecture: Cloud Run connects to Cloud SQL private IP (10.x.x.x) "
            "over VPC peering with mandatory TLS 1.3 (ssl_mode = ENCRYPTED_ONLY). Database has zero internet ingress/egress. "
            "Audit event flows write synchronously to dbo.AppraisoAuditEvents. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "infra/sql.tf; "
            "infra/storage.tf; "
            "docs/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md; "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.9": {
        "gcs_status": "NOT APPLICABLE TO GCS INFRASTRUCTURE (MSXI Corporate Policy Responsibility)",
        "gcs_details": (
            "Cloud Storage resides entirely within Google Cloud data centers where physical removable media is strictly prohibited. "
            "Raw appraisal evidence downloads to external media are restricted by application-level RBAC and signed URL short expiration."
        ),
        "sql_status": "NOT APPLICABLE TO CLOUD SQL INFRASTRUCTURE (MSXI Corporate Policy Responsibility)",
        "sql_details": (
            "Cloud SQL runs as a managed database service within Google Cloud infrastructure. Direct database exports to removable "
            "media are disabled; all backups reside in Google-managed backup storage vaults. Governed by MSXI USB policy."
        ),
        "proof_references": (
            "otherfiles/appraisocisdocument.xlsx (Sheet 3 Component Mapping: MSXI removable media controls); "
            "infra/sql.tf"
        )
    },
    "3.10": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "All GCS interactions with newaiproject-510015-appraiso-evidence-dev and newaiproject-510015-appraiso-quarantine-dev "
            "strictly enforce HTTPS / TLS 1.2+ over Google Cloud API endpoints (storage.googleapis.com). Unencrypted plaintext HTTP "
            "is rejected by Google edge proxies. Signed upload/download URLs require HTTPS."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Configured in infra/sql.tf: ip_configuration.ssl_mode = 'ENCRYPTED_ONLY'. Actively enforces TLS encryption for all SQL "
            "connections and rejects unencrypted plaintext TDS connections at the database engine level. Cloud Run backend connects "
            "via private IP VPC connector. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "infra/sql.tf (ssl_mode = ENCRYPTED_ONLY); "
            "infra/storage.tf; "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.11": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Verified on live buckets: 100% of stored objects and bucket metadata in newaiproject-510015-appraiso-evidence-dev and "
            "newaiproject-510015-appraiso-quarantine-dev are encrypted at rest using Google-Managed Encryption Keys (GMEK) utilizing "
            "AES-256. Zero unencrypted storage paths exist."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Configured in infra/sql.tf: Cloud SQL persistent disks and automated backups utilize Google-managed AES-256 encryption "
            "at rest by default. Deletion protection enabled. CMEK/TDE architecture documented if MSXI mandates customer-managed keys. "
            "Live DB instance deferred per safety."
        ),
        "proof_references": (
            "CIS3Files/CIS_3_Storage_Evidence_20261027_172423.csv; "
            "docs/CIS_3_4_STORAGE_RETENTION_AUDIT_PROOF.md; "
            "infra/sql.tf; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.12": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Physical storage segmentation implemented across buckets: Verified evidence is stored in newaiproject-510015-appraiso-evidence-dev, "
            "while uninspected uploads are isolated in newaiproject-510015-appraiso-quarantine-dev. Runtime IAM privileges segment creator and "
            "viewer access between upload and audit workflows."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Network and schema segmentation implemented in code: Cloud SQL placed in private VPC (var.vpc_network_id) with 0 public IP. "
            "Schema separates sensitive PII (Users) from audit records (Audits) and audit logs (AppraisoAuditEvents). Secret Manager credentials "
            "enforce principle of least privilege per application role. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "infra/storage.tf; "
            "infra/sql.tf; "
            "CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv; "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.13": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Live Cloud DLP / Sensitive Data Protection service deployed in us-central1: Service Agent service-854814512954@dlp-api.iam.gserviceaccount.com "
            "granted roles/storage.objectViewer. Inspection template appraiso-pii-inspection-template-dev active with 8 detectors. Discovery configuration "
            "appraiso-gcs-profiling active and RUNNING across GCS evidence buckets."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "Sensitive Data Protection discovery and profiling evaluated and planned for Cloud SQL in CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt. "
            "Targeted DLP profiling can bind to the database instance upon PROD deployment. Table classification matrix flags high-risk PII columns "
            "in Users and Dealerships for inspection. Live DB instance deferred per safety."
        ),
        "proof_references": (
            "CIS_3_SDP_PROFILING_EVIDENCE.csv; "
            "CIS3Files/CIS_3_CLOUD_SQL_CLASSIFIED_MATRIX.csv; "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    },
    "3.14": {
        "gcs_status": "DONE (100% Tested & Verified Live)",
        "gcs_details": (
            "Google Cloud Audit Logs active on project newaiproject-510015 for Cloud Storage (storage.googleapis.com) capturing DATA_READ, DATA_WRITE, "
            "and ADMIN_READ events. Tracks signed URL object downloads and runtime Service Account operations. No secrets or payload content logged."
        ),
        "sql_status": "READY IN CODE & SCRIPTS (Live Spin-up Deferred)",
        "sql_details": (
            "1) GCP Audit Logs configured in infra/sql.tf via google_project_iam_audit_config for sqladmin.googleapis.com capturing DATA_READ, "
            "DATA_WRITE, and ADMIN_READ. 2) Central immutable audit table dbo.AppraisoAuditEvents scripted in scripts/sp_Appraiso_Data_Disposal_Routine.sql "
            "with tamper-proof INSTEAD OF UPDATE, DELETE trigger capturing sensitive CRUD, human override, and AI actions. Live DB instance deferred."
        ),
        "proof_references": (
            "scripts/sp_Appraiso_Data_Disposal_Routine.sql; "
            "infra/sql.tf; "
            "CIS3Files/CIS_3_CLOUD_SQL_SECURITY_EVALUATION_REPORT.txt; "
            "gs://newaiproject-510015-appraiso-evidence-dev/cis-evidence/"
        )
    }
}

# Define Column Headers
headers = [
    "Framework",
    "Control_ID",
    "Control_Name",
    "Safeguard_Title",
    "Applicable_Components",
    "Target_State",
    "Steps_to_Perform",
    "Steps_to_Validate",
    "Expected_Validation_Result",
    "Additional_Trusted_Resources",
    "Cloud_Storage_GCS_Status_and_Live_Implementation",
    "Cloud_SQL_Status_and_Code_Implementation",
    "Audit_Evidence_Artifact_References"
]

rows_output = []

for item in raw_data:
    cid = item['B'].strip()
    mapping = compliance_mappings.get(cid, {})
    
    gcs_text = f"[{mapping.get('gcs_status', 'N/A')}] {mapping.get('gcs_details', '')}"
    sql_text = f"[{mapping.get('sql_status', 'N/A')}] {mapping.get('sql_details', '')}"
    proof_text = mapping.get('proof_references', '')
    
    row = [
        item.get('A', 'CIS Controls v8.1'),
        cid,
        item.get('C', 'Data Protection'),
        item.get('D', ''),
        item.get('K', ''),
        item.get('O', ''),
        item.get('P', ''),
        item.get('R', ''),
        item.get('S', ''),
        item.get('AB', ''),
        gcs_text,
        sql_text,
        proof_text
    ]
    rows_output.append(row)

# 1. Write CSV with UTF-8 BOM
csv_path = os.path.join("CIS3Files", "CIS_3_APPRAISO_COMPLIANCE_STATUS_SHEET.csv")
with open(csv_path, 'w', encoding='utf-8-sig', newline='') as f:
    writer = csv.writer(f)
    writer.writerow(headers)
    writer.writerows(rows_output)
print(f"Generated CSV: {csv_path}")

# 2. Write Excel XLSX with beautiful styling
wb = openpyxl.Workbook()
ws = wb.active
ws.title = "CIS 3 Appraiso Status"

# Header styles
header_fill = PatternFill(start_color="1F497D", end_color="1F497D", fill_type="solid")
header_font = Font(name="Segoe UI", size=11, bold=True, color="FFFFFF")
header_align = Alignment(horizontal="center", vertical="center", wrap_text=True)

# Data styles
data_font = Font(name="Segoe UI", size=10)
data_align_top = Alignment(horizontal="left", vertical="top", wrap_text=True)
data_align_center = Alignment(horizontal="center", vertical="top")

thin_border = Border(
    left=Side(style='thin', color='D9D9D9'),
    right=Side(style='thin', color='D9D9D9'),
    top=Side(style='thin', color='D9D9D9'),
    bottom=Side(style='thin', color='D9D9D9')
)

# Status highlights
done_fill = PatternFill(start_color="E2EFDA", end_color="E2EFDA", fill_type="solid") # light green
code_fill = PatternFill(start_color="FFF2CC", end_color="FFF2CC", fill_type="solid") # light yellow
na_fill = PatternFill(start_color="F2F2F2", end_color="F2F2F2", fill_type="solid")   # light gray

# Write headers
ws.append(headers)
for col_num in range(1, len(headers) + 1):
    cell = ws.cell(row=1, column=col_num)
    cell.fill = header_fill
    cell.font = header_font
    cell.alignment = header_align
    cell.border = thin_border
ws.row_dimensions[1].height = 35

# Write data
for row_idx, row_data in enumerate(rows_output, start=2):
    ws.append(row_data)
    ws.row_dimensions[row_idx].height = 110  # comfortable height for multiline text
    
    for col_idx, val in enumerate(row_data, start=1):
        cell = ws.cell(row=row_idx, column=col_idx)
        cell.font = data_font
        cell.border = thin_border
        
        # Center align ID and Framework
        if col_idx in [1, 2]:
            cell.alignment = data_align_center
        else:
            cell.alignment = data_align_top
            
        # Highlight GCS column
        if col_idx == 11:
            if "[DONE" in str(val):
                cell.fill = done_fill
            elif "[NOT APPLICABLE" in str(val):
                cell.fill = na_fill
        # Highlight SQL column
        elif col_idx == 12:
            if "[READY IN CODE" in str(val):
                cell.fill = code_fill
            elif "[NOT APPLICABLE" in str(val):
                cell.fill = na_fill

# Column widths
col_widths = {
    1: 16,  # Framework
    2: 12,  # Control_ID
    3: 16,  # Control_Name
    4: 25,  # Safeguard_Title
    5: 25,  # Applicable_Components
    6: 35,  # Target_State
    7: 40,  # Steps_to_Perform
    8: 35,  # Steps_to_Validate
    9: 30,  # Expected_Validation_Result
    10: 30, # Additional_Trusted_Resources
    11: 45, # GCS Status & Implementation
    12: 45, # SQL Status & Implementation
    13: 35  # Proof References
}

for col_idx, width in col_widths.items():
    col_letter = get_column_letter(col_idx)
    ws.column_dimensions[col_letter].width = width

xlsx_path = os.path.join("CIS3Files", "CIS_3_APPRAISO_COMPLIANCE_STATUS_SHEET.xlsx")
wb.save(xlsx_path)
print(f"Generated Excel: {xlsx_path}")
