# ==============================================================================
# CIS 11.1 DAY-1 TEMPLATE: Cloud Storage Buckets Recovery & Protection Settings
# Covers: DC-01 (Evidence), DC-09 (Signed Reports), DC-11 (TF State), DC-21 (Docs)
# NOTE: Template only - ensures every persistent bucket is created with CIS 11.1
#       versioning, 7-day soft delete, UBLA, and Public Access Prevention.
# ==============================================================================

locals {
  # Define each persistent Appraiso bucket created in a new environment
  persistent_buckets = {
    "evidence" = {
      name                 = "${var.project_id}-appraiso-evidence-${var.environment}"
      data_class           = "confidential"
      category_id          = "dc-01"
      recovery_tier        = "tier-2-high-priority"
      noncurrent_keep_days = 30
      versions_to_keep     = 3
    }
    "audit-reports" = {
      name                 = "${var.project_id}-appraiso-audit-reports-${var.environment}"
      data_class           = "confidential"
      category_id          = "dc-09"
      recovery_tier        = "tier-2-high-priority"
      noncurrent_keep_days = 90
      versions_to_keep     = 5
    }
    "reference-docs" = {
      name                 = "${var.project_id}-appraiso-reference-docs-${var.environment}"
      data_class           = "internal"
      category_id          = "dc-21"
      recovery_tier        = "tier-3-supporting"
      noncurrent_keep_days = 30
      versions_to_keep     = 3
    }
    "tfstate" = {
      name                 = "${var.project_id}-tfstate"
      data_class           = "internal"
      category_id          = "dc-11"
      recovery_tier        = "tier-0-foundation"
      noncurrent_keep_days = 30
      versions_to_keep     = 10
    }
  }
}

resource "google_storage_bucket" "persistent_data_buckets" {
  for_each      = local.persistent_buckets
  name          = each.value.name
  location      = var.region
  storage_class = "STANDARD"

  # CIS 11.1 Backup Security: Block public exposure & enforce IAM uniformity
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # CIS 11.1 Recovery: Object versioning prevents silent overwrite/delete loss
  versioning {
    enabled = true
  }

  # CIS 11.1 Recovery: Minimum 7-day soft-delete window (604800 seconds)
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  # Keep recent object versions for point-in-time file recovery without runaway cost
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
    recovery_tier     = each.value.recovery_tier
    cis_control_scope = "cis-11-data-recovery"
    public_access     = "no"
    managed_by        = "terraform"
  }
}
