# ==============================================================================
# CIS 11.3 DAY-1 TEMPLATE: Cloud SQL Backup Encryption & Private Network Security
# Enforces private VPC IP, TLS SSL ENCRYPTED_ONLY, and accidental deletion protection.
# ==============================================================================

resource "google_sql_database_instance" "appraiso_sql_hardened_security" {
  count            = var.enable_sql_instance ? 1 : 0
  name             = "${var.project_id}-sql-${var.environment}"
  database_version = "SQLSERVER_2019_STANDARD"
  region           = var.region

  # CIS 11.3 Protection: Prevent accidental or malicious deletion of database
  deletion_protection = true

  settings {
    tier = var.sql_tier

    # CIS 11.3 Encryption in Transit & Perimeter Lockdown
    ip_configuration {
      ipv4_enabled    = false                                                # Zero public exposure
      private_network = var.vpc_network_id != "" ? var.vpc_network_id : null # Private VPC only
      ssl_mode        = "ENCRYPTED_ONLY"                                     # Enforces TLS/SSL in transit
    }

    backup_configuration {
      enabled                        = true
      start_time                     = "02:00"
      point_in_time_recovery_enabled = true
      backup_retention_settings {
        retained_backups = 30
        retention_unit   = "COUNT"
      }
    }

    user_labels = {
      environment       = var.environment
      cis_control_scope = "cis-11-3-protect-recovery-data"
      public_access     = "no"
      ssl_enforced      = "encrypted-only"
      managed_by        = "terraform"
    }
  }
}
