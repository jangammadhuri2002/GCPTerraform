# ==============================================================================
# CIS 11.4 DAY-1 TEMPLATE: Cloud SQL Isolated Export Destination Storage Path
# Enforces automated Cloud SQL database export pathway to the isolated vault.
# ==============================================================================

# Grant Cloud SQL Service Agent objectAdmin on the isolated vault to write automated exports
resource "google_storage_bucket_iam_member" "cloudsql_export_to_vault" {
  bucket = google_storage_bucket.isolated_recovery_vault.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-cloud-sql.iam.gserviceaccount.com"
}

data "google_project" "current" {
  project_id = var.project_id
}
