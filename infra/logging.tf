# ==============================================================================
# APPRAISO AUDIT LOGGING & SECURITY SINKS (CIS 3.14, CIS 8.1, 8.2, 8.3, 8.9, 8.10)
# Categories: DC-09 (Security & Cloud Audit Logs - Tier: Confidential)
#             DC-10 (System Traces & Operational Logs - Tier: Internal)
# ==============================================================================

# 1. Enable Cloud Logging API
resource "google_project_service" "logging" {
  project            = var.project_id
  service            = "logging.googleapis.com"
  disable_on_destroy = false
}

# 2. CIS 8.3 & CIS 8.10: Centralized Compliance Log Bucket with 365-Day Retention
resource "google_logging_project_bucket_config" "compliance_audit_bucket" {
  project        = var.project_id
  location       = "global"
  bucket_id      = "appraiso-audit-logs-${var.environment}"
  description    = "Centralized CIS compliance audit log bucket for Appraiso (365-day retention)"
  retention_days = 365

  # Locked retention policy (irreversible immutability - controlled via variable)
  locked = var.lock_audit_log_retention

  depends_on = [google_project_service.logging]
}

# 3. CIS 8.2, CIS 8.9: Aggregated Security & Compliance Log Sink
resource "google_logging_project_sink" "compliance_audit_sink" {
  name        = "appraiso-compliance-sink-${var.environment}"
  project     = var.project_id
  destination = "logging.googleapis.com/projects/${var.project_id}/locations/global/buckets/${google_logging_project_bucket_config.compliance_audit_bucket.bucket_id}"

  # Capture: Cloud Audit Logs, GCS Data Access, SQL Data Access, Secret Manager Access, Cloud Armor WAF
  filter = <<EOT
LOG_ID("cloudaudit.googleapis.com/activity") OR
LOG_ID("cloudaudit.googleapis.com/data_access") OR
LOG_ID("cloudaudit.googleapis.com/system_event") OR
resource.type="gcs_bucket" OR
resource.type="cloudsql_database" OR
resource.type="secretmanager.googleapis.com/Secret" OR
resource.type="http_load_balancer"
EOT

  unique_writer_identity = true

  depends_on = [google_logging_project_bucket_config.compliance_audit_bucket]
}

# 4. CIS 3.14: Enable Cloud Audit Data Access Logs for Sensitive Services
resource "google_project_iam_audit_config" "gcs_audit_config" {
  project = var.project_id
  service = "storage.googleapis.com"

  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
  audit_log_config {
    log_type = "ADMIN_READ"
  }
}

resource "google_project_iam_audit_config" "secretmanager_audit_config" {
  project = var.project_id
  service = "secretmanager.googleapis.com"

  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
  audit_log_config {
    log_type = "ADMIN_READ"
  }
}

# Note: sqladmin.googleapis.com is already defined in infra/sql.tf to avoid duplicate resource conflicts

# 5. CIS 3.13: Long-Term GCS Compliance Log Archive Sink for Asynchronous DLP Profiling
# Exports compliance audit logs and container logs to the long-term evidence storage bucket
# so they are automatically included in monthly Sensitive Data Protection discovery profiling.
resource "google_logging_project_sink" "gcs_log_archive_sink" {
  name        = "appraiso-gcs-log-archive-sink-${var.environment}"
  project     = var.project_id
  destination = "storage.googleapis.com/${google_storage_bucket.evidence_bucket.name}"

  # Filter: Cloud Audit Activity, Data Access, and Cloud Run API operational traces
  filter = <<EOT
LOG_ID("cloudaudit.googleapis.com/activity") OR
LOG_ID("cloudaudit.googleapis.com/data_access") OR
resource.type="cloud_run_revision"
EOT

  unique_writer_identity = true

  depends_on = [
    google_project_service.logging,
    google_storage_bucket.evidence_bucket
  ]
}

# Grant the Sink's unique service account objectCreator permissions on the evidence bucket
resource "google_storage_bucket_iam_member" "log_sink_gcs_writer" {
  bucket = google_storage_bucket.evidence_bucket.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.gcs_log_archive_sink.writer_identity
}
