# ==============================================================================
# CIS 11.1 DAY-1 TEMPLATE: Cloud SQL (MS SQL) Data Recovery Settings
# Covers: DC-02, DC-03, DC-04, DC-06, DC-07, DC-18, DC-22 (Tier 1 - Mission Critical)
# NOTE: Template only - drop into infra/ when creating or standardizing Cloud SQL.
# ==============================================================================

resource "google_sql_database_instance" "appraiso_sql_template" {
  count            = var.enable_sql_instance ? 1 : 0
  name             = "${var.project_id}-sql-${var.environment}"
  database_version = "SQLSERVER_2019_STANDARD"
  region           = var.region

  # CIS 11.1 / Backup Security: Prevent accidental deletion of the database instance
  deletion_protection = true

  settings {
    tier = var.sql_tier

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.vpc_network_id != "" ? var.vpc_network_id : null
      ssl_mode        = "ENCRYPTED_ONLY"
    }

    # CIS 11.1 Tier 1 Targets: RTO <= 4 Hours, RPO <= 15 Minutes
    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true # 7-day continuous transaction log recovery (PITR)
      start_time                     = "02:00"
      backup_retention_settings {
        retained_backups = 30 # Retain 30 automated daily backups
        retention_unit   = "COUNT"
      }
    }

    user_labels = {
      environment       = var.environment
      cis_control_scope = "cis-11-data-recovery"
      recovery_tier     = "tier-1-mission-critical"
      rpo_target        = "15m-pitr"
      managed_by        = "terraform"
    }
  }
}
