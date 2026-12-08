# ==============================================================================
# CIS 11.1 / 11.3 / 11.4 TEMPLATE: Protected Recovery Vault Bucket
# NOTE: Template only - dedicated vault for cross-copy/isolated critical backups.
# ==============================================================================

resource "google_storage_bucket" "recovery_vault" {
  name          = "${var.project_id}-appraiso-recovery-vault-${var.environment}"
  location      = var.backup_location
  storage_class = "STANDARD"

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  retention_policy {
    retention_period = var.backup_retention_days * 86400
    is_locked        = var.lock_recovery_retention
  }

  labels = {
    environment       = var.environment
    managed_by        = "terraform"
    cis_control_scope = "cis-11-data-recovery"
    data_class        = "confidential"
    public_access     = "no"
  }
}
