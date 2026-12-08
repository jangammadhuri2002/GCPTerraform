# ==============================================================================
# CIS 11.3 DAY-1 TEMPLATE: IAM Least Privilege & Separation of Duties
# Ensures the runtime SA cannot delete or modify recovery data/backups.
# ==============================================================================

# 1. Environment Runtime Service Account
resource "google_service_account" "appraiso_runtime_sa" {
  account_id   = "appraiso-backend-${var.environment}"
  display_name = "Appraiso Backend Runtime Service Account (${var.environment})"
  description  = "Dedicated least-privilege runtime SA - ZERO admin or delete permissions on recovery data"
}

# 2. Grant Read-Only (objectViewer) on Evidence Bucket
resource "google_storage_bucket_iam_member" "runtime_evidence_viewer" {
  bucket = "${var.project_id}-appraiso-evidence-${var.environment}"
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.appraiso_runtime_sa.email}"
}

# 3. Grant Write-Only (objectCreator) for Uploading New Vehicle Jobs
# Note: objectCreator DOES NOT have permission to delete objects or overwrite versions!
resource "google_storage_bucket_iam_member" "runtime_evidence_creator" {
  bucket = "${var.project_id}-appraiso-evidence-${var.environment}"
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.appraiso_runtime_sa.email}"
}

# 4. Zero Access to Recovery Vault:
# The runtime SA is deliberately NOT granted any role on appraiso-recovery-vault-*
