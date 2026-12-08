# ==============================================================================
# CIS 11.5 DAY-1 TEMPLATE: Isolated Testing & Non-Destructive Restore Environment
# Provides temporary isolated testing buckets and clone configurations for drills.
# ==============================================================================

# 1. Dedicated Isolated Test Restoration Bucket for Media & Report Drills
# Automatically purges restored test objects after 1 day to eliminate cost overhead.
resource "google_storage_bucket" "test_restore_staging" {
  count         = var.enable_test_restore_bucket ? 1 : 0
  name          = "${var.project_id}-appraiso-test-restore-${var.environment}"
  location      = var.region
  storage_class = "STANDARD"

  # CIS 11.5 Non-Destructive Security: Enforce PAP & UBLA even on test staging
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # Automatic 1-Day Purge for temporary restored test files
  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 1 # Auto-delete restored sample objects after 24 hours
    }
  }

  labels = {
    environment       = var.environment
    cis_control_scope = "cis-11-5-test-data-recovery"
    purpose           = "isolated-restore-drill"
    public_access     = "no"
    managed_by        = "terraform"
  }
}
