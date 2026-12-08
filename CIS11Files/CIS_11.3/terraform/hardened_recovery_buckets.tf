# ==============================================================================
# CIS 11.3 DAY-1 TEMPLATE: Hardened Recovery Buckets Protection
# Enforces AES-256 GMEK, Public Access Prevention, UBLA, Versioning & Soft Delete.
# ==============================================================================

locals {
  hardened_recovery_buckets = {
    "evidence" = {
      name                 = "${var.project_id}-appraiso-evidence-${var.environment}"
      data_class           = "confidential"
      category_id          = "dc-01"
      noncurrent_keep_days = 30
      versions_to_keep     = 3
    }
    "audit-reports" = {
      name                 = "${var.project_id}-appraiso-audit-reports-${var.environment}"
      data_class           = "confidential"
      category_id          = "dc-09"
      noncurrent_keep_days = 90
      versions_to_keep     = 5
    }
    "qdrant-backup" = {
      name                 = "${var.project_id}-qdrant-backup-${var.environment}"
      data_class           = "confidential"
      category_id          = "dc-05"
      noncurrent_keep_days = 90
      versions_to_keep     = 3
    }
    "recovery-vault" = {
      name                 = "${var.project_id}-appraiso-recovery-vault-${var.environment}"
      data_class           = "confidential"
      category_id          = "dc-vault"
      noncurrent_keep_days = 90
      versions_to_keep     = 5
    }
  }
}

resource "google_storage_bucket" "protected_recovery_buckets" {
  for_each      = local.hardened_recovery_buckets
  name          = each.value.name
  location      = var.region
  storage_class = "STANDARD"

  # CIS 11.3 Core: Zero Public Exposure
  public_access_prevention    = "enforced"
  uniform_bucket_level_access = true

  # CIS 11.3 Core: Tamper-Proof Immutability
  versioning {
    enabled = true
  }

  # CIS 11.3 Core: 7-Day Soft Delete Recovery Buffer
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      num_newer_versions         = each.value.versions_to_keep
      days_since_noncurrent_time = each.value.noncurrent_keep_days
    }
  }

  labels = {
    environment       = var.environment
    data_class        = each.value.data_class
    category_id       = each.value.category_id
    cis_control_scope = "cis-11-3-protect-recovery-data"
    public_access     = "no"
    encryption        = "aes-256"
    managed_by        = "terraform"
  }
}
