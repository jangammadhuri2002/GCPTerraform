# ==============================================================================
# CIS 11.2 DAY-1 TEMPLATE: Qdrant Vector DB GCE Disk Daily Snapshot Schedule
# Enforces automated daily disk snapshot at 02:00 UTC with 30-day retention.
# ==============================================================================

# 1. Compute Resource Policy for Automated Daily Disk Snapshots
resource "google_compute_resource_policy" "qdrant_automated_snapshot_schedule" {
  name   = "appraiso-qdrant-daily-snapshot-${var.environment}"
  region = var.region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = "02:00" # Daily off-peak automated snapshot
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
        cis_control_scope = "cis-11-2-automated-backups"
        asset_id          = "dc-05"
      }
    }
  }
}

# 2. Qdrant Persistent SSD Disk
resource "google_compute_disk" "qdrant_vector_disk" {
  count = var.enable_qdrant_vm ? 1 : 0
  name  = "qdrant-${var.environment}-data-disk"
  type  = "pd-ssd"
  zone  = var.zone
  size  = var.qdrant_disk_size_gb

  labels = {
    environment       = var.environment
    cis_control_scope = "cis-11-2-automated-backups"
    asset_id          = "dc-05"
    managed_by        = "terraform"
  }
}

# 3. Attach Snapshot Schedule Directly to Disk on Day 1
resource "google_compute_disk_resource_policy_attachment" "qdrant_snapshot_attachment" {
  count = var.enable_qdrant_vm ? 1 : 0
  name  = google_compute_resource_policy.qdrant_automated_snapshot_schedule.name
  disk  = google_compute_disk.qdrant_vector_disk[0].name
  zone  = var.zone
}
