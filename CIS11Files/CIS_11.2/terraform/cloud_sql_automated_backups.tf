# ==============================================================================
# CIS 11.2 DAY-1 TEMPLATE: Cloud SQL Automated Daily Backups & 7-Day PITR
# Enforces automated daily execution at 02:00 UTC, 30-backup retention, and PITR.
# ==============================================================================

resource "google_sql_database_instance" "appraiso_sql_automated_backups" {
  count            = var.enable_sql_instance ? 1 : 0
  name             = "${var.project_id}-sql-${var.environment}"
  database_version = "SQLSERVER_2019_STANDARD"
  region           = var.region

  deletion_protection = true

  settings {
    tier = var.sql_tier

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.vpc_network_id != "" ? var.vpc_network_id : null
      ssl_mode        = "ENCRYPTED_ONLY"
    }

    # CIS 11.2 Core Automation Configuration
    backup_configuration {
      enabled                        = true
      start_time                     = var.sql_backup_start_time # Daily at 02:00 UTC
      point_in_time_recovery_enabled = true                     # Continuous WAL archiving (PITR)
      backup_retention_settings {
        retained_backups = var.sql_retained_backups # 30 daily automated backups
        retention_unit   = "COUNT"
      }
    }

    user_labels = {
      environment       = var.environment
      cis_control_scope = "cis-11-2-automated-backups"
      backup_frequency  = "daily-automated"
      backup_start_time = "02-00-utc"
      managed_by        = "terraform"
    }
  }
}
