# ==============================================================================
# CIS 11.4 DAY-1 TEMPLATE: Isolated Recovery Vault with Object Retention Lock (WORM)
# Dedicated isolated destination physically protected against unauthorized deletion.
# ==============================================================================

resource "google_storage_bucket" "isolated_recovery_vault" {
  name          = "${var.project_id}-appraiso-recovery-vault-${var.environment}"
  location      = var.vault_location
  storage_class = "STANDARD"

  # CIS 11.4 Core: Physical Perimeter Lockdown
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # CIS 11.4 Core: Versioning & Soft Delete Buffers
  versioning {
    enabled = true
  }

  soft_delete_policy {
    retention_duration_seconds = 604800 # 7-day soft-delete buffer
  }

  # CIS 11.4 Core: GCS Object Retention Lock (WORM Immutability)
  # Once locked, NO ONE (not even Project Owner or Billing Admin) can delete objects.
  retention_policy {
    retention_period = var.vault_retention_days * 86400
    is_locked        = var.lock_vault_retention
  }

  labels = {
    environment       = var.environment
    cis_control_scope = "cis-11-4-isolated-recovery-instance"
    isolation_tier    = "out-of-band-vault"
    data_class        = "confidential"
    public_access     = "no"
    managed_by        = "terraform"
  }
}
