# ==============================================================================
# CIS 11.1 DAY-1 TEMPLATE: Qdrant Vector DB GCE Disk & Snapshot Schedule
# Covers: DC-05 (AI Vector Embeddings - Tier 2, RTO <= 8h, RPO <= 24h)
# NOTE: Template only - attaches automated daily disk snapshots at disk creation
#       time and provisions the Qdrant GCS collection backup bucket.
# ==============================================================================

# 1. Daily Disk Snapshot Policy (02:00 UTC, 30-day retention, kept on disk delete)
resource "google_compute_resource_policy" "qdrant_daily_snapshot_policy" {
  name   = "appraiso-qdrant-daily-snapshot-${var.environment}"
  region = var.region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = "02:00"
      }
    }

    retention_policy {
      max_retention_days    = var.snapshot_retention_days
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }

    snapshot_properties {
      storage_locations = [var.region]
      guest_flush       = true
      labels = {
        environment       = var.environment
        cis_control_scope = "cis-11-data-recovery"
        asset_id          = "dc-05"
      }
    }
  }
}

# 2. Dedicated Persistent Data Disk for Qdrant Vector DB
resource "google_compute_disk" "qdrant_data_disk" {
  count = var.enable_qdrant_vm ? 1 : 0
  name  = "qdrant-${var.environment}-data-disk"
  type  = "pd-ssd"
  zone  = var.zone
  size  = var.qdrant_disk_size_gb

  labels = {
    environment       = var.environment
    cis_control_scope = "cis-11-data-recovery"
    asset_id          = "dc-05"
    managed_by        = "terraform"
  }
}

# 3. Attach Daily Snapshot Policy directly to the Qdrant Disk on Day 1
resource "google_compute_disk_resource_policy_attachment" "qdrant_snapshot_attach" {
  count = var.enable_qdrant_vm ? 1 : 0
  name  = google_compute_resource_policy.qdrant_daily_snapshot_policy.name
  disk  = google_compute_disk.qdrant_data_disk[0].name
  zone  = var.zone
}

# 4. Qdrant Collection Backup Bucket (e.g., prod-qdrant-backup / npdqdrant-backup)
resource "google_storage_bucket" "qdrant_backup_bucket" {
  name          = "${var.project_id}-qdrant-backup-${var.environment}"
  location      = var.region
  storage_class = "STANDARD"

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 90
    }
  }

  labels = {
    environment       = var.environment
    cis_control_scope = "cis-11-data-recovery"
    asset_id          = "dc-05"
    public_access     = "no"
    managed_by        = "terraform"
  }
}
