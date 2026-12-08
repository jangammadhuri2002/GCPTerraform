# ==============================================================================
# CIS 11.4 DAY-1 TEMPLATE: Isolated Access Profile IAM Policy
# Strictly denies production workload runtime accounts access to the vault.
# ==============================================================================

# 1. Dedicated Cloud Security / Disaster Recovery Lead Access
# Only authorized DR leads can inspect or restore from the vault during an incident.
resource "google_storage_bucket_iam_member" "dr_lead_vault_viewer" {
  for_each = toset(var.security_dr_lead_members)
  bucket   = google_storage_bucket.isolated_recovery_vault.name
  role     = "roles/storage.objectViewer"
  member   = each.value
}

# 2. Automated Disaster Recovery Pipeline Service Account
# Dedicated identity used exclusively to push daily database dumps and report syncs.
resource "google_service_account" "dr_sync_sa" {
  account_id   = "appraiso-dr-sync-${var.environment}"
  display_name = "Appraiso Disaster Recovery Sync Service Account (${var.environment})"
  description  = "Dedicated out-of-band sync identity - isolated from production web API runtime"
}

# 3. Grant the isolated sync identity Creator permissions on the vault
resource "google_storage_bucket_iam_member" "dr_sync_vault_creator" {
  bucket = google_storage_bucket.isolated_recovery_vault.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.dr_sync_sa.email}"
}

# NOTE ON ISOLATION:
# The standard application runtime SA (appraiso-backend-${var.environment}) is
# DELIBERATELY NOT GRANTED ANY ACCESS to this vault, establishing the isolated access profile.
