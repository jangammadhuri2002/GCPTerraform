# ==============================================================================
# CIS 11.2 DAY-1 TEMPLATE: Automated Backup Failure Alerting Policy
# Configures Cloud Monitoring Alert Policy to detect failed backups & snapshots.
# ==============================================================================

resource "google_monitoring_alert_policy" "backup_failure_alert" {
  count        = var.alert_notification_channel_id != "" ? 1 : 0
  project      = var.project_id
  display_name = "Appraiso - Cloud SQL / Snapshot Backup Failure Alert (${var.environment})"
  combiner     = "OR"

  conditions {
    display_name = "Cloud SQL Backup Run Failure Detected"
    condition_matched_log {
      filter = <<-EOT
        resource.type="cloudsql_database"
        protoPayload.methodName="cloudsql.instances.backupRun"
        severity>=ERROR
      EOT
    }
  }

  notification_channels = [var.alert_notification_channel_id]

  alert_strategy {
    auto_close = "86400s" # 24 hours
  }

  documentation {
    content   = "CIS Safeguard 11.2 Notification: An automated backup operation failed on Appraiso Cloud SQL in project ${var.project_id}. Check Cloud SQL backup history and error logs immediately."
    mime_type = "text/markdown"
  }

  user_labels = {
    environment       = var.environment
    cis_control_scope = "cis-11-2-automated-backups"
    managed_by        = "terraform"
  }
}
