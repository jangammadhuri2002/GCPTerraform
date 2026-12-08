# ==============================================================================
# CLOUD SQL FOR MICROSOFT SQL SERVER (CIS Safeguards 3.2, 3.3, 3.4, 3.7, 3.10, 3.11)
# Fully parameterized and reusable across any GCP Project.
# ==============================================================================

resource "google_sql_database_instance" "appraiso_sqlserver" {
  count            = var.enable_sql_instance ? 1 : 0
  name             = var.sql_instance_name != "" ? var.sql_instance_name : "${var.project_id}-sql-${var.environment}"
  database_version = var.sql_database_version
  region           = var.region

  # CIS 6.9 & CIS 3.4: Accidental deletion protection
  deletion_protection = var.sql_deletion_protection

  settings {
    tier = var.sql_tier

    # =========================================================================
    # CIS 3.3 & CIS 6.7: NETWORK LOCKDOWN (Private IP Only, No Internet Route)
    # =========================================================================
    ip_configuration {
      ipv4_enabled    = false                                                # NO public IP on the internet (CIS 6.7)
      private_network = var.vpc_network_id != "" ? var.vpc_network_id : null # Private VPC Peering only (CIS 3.3)
      ssl_mode        = "ENCRYPTED_ONLY"                                     # CIS 3.10 / CIS 6.4: Enforces TLS/SSL in transit
    }

    # =========================================================================
    # CIS 3.4 & DC-10: RETENTION & BACKUP CONFIGURATION
    # =========================================================================
    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true # 7-day Point-in-Time Recovery
      backup_retention_settings {
        retained_backups = 30 # Retain 30 days of automated backups
        retention_unit   = "COUNT"
      }
    }

    # =========================================================================
    # CIS 7.1 & CIS 7.3: AUTOMATED PATCHING & MAINTENANCE WINDOW
    # =========================================================================
    maintenance_window {
      day          = 7        # Sunday
      hour         = 2        # 02:00 AM UTC
      update_track = "stable" # Receive verified, stable patches
    }

    # =========================================================================
    # CIS 3.3 / GCP BENCHMARK HARDENING FLAGS
    # =========================================================================
    database_flags {
      name  = "cross db ownership chaining"
      value = "off" # CIS 6.3.2
    }

    database_flags {
      name  = "contained database authentication"
      value = "off" # CIS 6.3.7
    }

    # =========================================================================
    # CIS 3.2 & CIS 3.7: DATA CLASSIFICATION & INVENTORY LABELS
    # =========================================================================
    user_labels = {
      environment            = var.environment
      data_class             = "confidential" # CIS 3.7 Classification Tier
      category_id            = "dc-04"        # CIS 3.2 Technical Inventory ID
      cis_control_scope      = "cis-3-data-protection"
      public_access          = "no"           # Confirms Public Access is Disabled
      confidentiality_status = "confidential" # Tagged based on Public Access Lock
      managed_by             = "terraform"
    }
  }
}

# ==============================================================================
# APPRAISO PRIMARY DATABASE
# ==============================================================================
resource "google_sql_database" "appraiso_db" {
  count    = var.enable_sql_instance ? 1 : 0
  name     = var.db_name
  instance = google_sql_database_instance.appraiso_sqlserver[0].name
}

# ==============================================================================
# DATABASE USER (Restricted Credentials)
# ==============================================================================
resource "google_sql_user" "appraiso_user" {
  count    = var.enable_sql_instance ? 1 : 0
  name     = var.sql_admin_username
  instance = google_sql_database_instance.appraiso_sqlserver[0].name
  password = var.sql_admin_password
}

# ==============================================================================
# SECRET MANAGER: CREDENTIAL RESTRICTION (CIS 3.3 / Zero Hardcoded Passwords)
# ==============================================================================
resource "google_secret_manager_secret" "sql_credentials" {
  count     = var.enable_sql_instance ? 1 : 0
  secret_id = "appraiso-sql-credentials-${var.environment}"

  replication {
    auto {}
  }

  labels = {
    environment       = var.environment
    data_class        = "restricted"
    managed_by        = "terraform"
    cis_control_scope = "cis-3-data-protection"
  }
}

resource "google_secret_manager_secret_version" "sql_credentials_version" {
  count       = var.enable_sql_instance ? 1 : 0
  secret      = google_secret_manager_secret.sql_credentials[0].id
  secret_data = jsonencode({
    database_engine = var.sql_database_version
    database_name   = var.db_name
    username        = var.sql_admin_username
    password        = var.sql_admin_password
    private_ip      = google_sql_database_instance.appraiso_sqlserver[0].private_ip_address
    connection_name = google_sql_database_instance.appraiso_sqlserver[0].connection_name
    ssl_mode        = "ENCRYPTED_ONLY"
  })
}

# Grant Cloud Run runtime service account access to read Secret Manager credentials
resource "google_secret_manager_secret_iam_member" "backend_sql_secret_reader" {
  count     = var.enable_sql_instance ? 1 : 0
  secret_id = google_secret_manager_secret.sql_credentials[0].id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.appraiso_runtime.email}"
}

# ==============================================================================
# CLOUD AUDIT DATA ACCESS LOGS (CIS 3.3 / Audit Logging for Data Services)
# ==============================================================================
resource "google_project_iam_audit_config" "sql_audit_logs" {
  count   = var.enable_sql_instance ? 1 : 0
  project = var.project_id
  service = "sqladmin.googleapis.com"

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

