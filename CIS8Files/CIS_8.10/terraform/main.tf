/**
 * Appraiso Enterprise Security Architecture
 * CIS Control 8: Safeguard 8.10 — Retain Audit Logs
 * 
 * Terraform Blueprint for:
 * 1. Cloud Storage Archive Bucket with 400-day Retention Lock Policy
 * 2. Automated Tiered Lifecycle Rules (Hot -> Nearline @ 30d -> Coldline @ 90d -> Purge @ 400d)
 * 3. Log Router Sink archiving all audit logs to the long-term immutable bucket
 * 4. Storage IAM bindings for sink service account
 */

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# --------------------------------------------------------------------------------------------------
# 1. Central Immutable Audit Log Retention Archive Bucket
# --------------------------------------------------------------------------------------------------
resource "google_storage_bucket" "audit_log_archive_bucket" {
  name          = "appraiso-audit-logs-archive-${var.project_id}"
  project       = var.project_id
  location      = var.storage_location
  storage_class = "STANDARD"

  # Enforce Uniform Bucket-Level Access (No ACL tampering)
  uniform_bucket_level_access = true

  # Enable Object Versioning for forensic protection against accidental overwrites
  versioning {
    enabled = true
  }

  # ------------------------------------------------------------------------------------------------
  # 400-Day Immutable Retention Policy (Bucket Lock)
  # 34,560,000 seconds = 400 days (Exceeds CIS 365-day requirement by 35 days)
  # ------------------------------------------------------------------------------------------------
  retention_policy {
    retention_period = 34560000
    is_locked        = var.lock_retention_policy
  }

  # ------------------------------------------------------------------------------------------------
  # Tiered Lifecycle Rules: Optimizes Cost while Preserving Forensic Access
  # ------------------------------------------------------------------------------------------------
  
  # Stage 1: Transition to NEARLINE after 30 days (Warm Tier)
  lifecycle_rule {
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
    condition {
      age = 30
    }
  }

  # Stage 2: Transition to COLDLINE after 90 days (Cold / Compliance Archive Tier)
  lifecycle_rule {
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
    condition {
      age = 90
    }
  }

  # Stage 3: Secure Destruction / Purge after 400 days (GDPR / Data Minimization)
  # Note: GCS will only delete if the retention policy has expired and NO legal hold is active
  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 400
    }
  }

  labels = {
    compliance  = "cis-control-8-10"
    data_class  = "audit-logs"
    environment = var.environment
    managed_by  = "terraform"
  }
}

# --------------------------------------------------------------------------------------------------
# 2. Log Router Sink: Streams All Enterprise Audit Logs to Retention Archive Bucket
# --------------------------------------------------------------------------------------------------
resource "google_logging_project_sink" "retention_archive_sink" {
  name        = "sk-appraiso-audit-archive-to-gcs"
  project     = var.project_id
  description = "Routes 100% of audit logs to 400-day immutable storage bucket (CIS 8.10)"

  destination = "storage.googleapis.com/${google_storage_bucket.audit_log_archive_bucket.name}"

  # High-fidelity filter capturing all enterprise audit categories
  filter = <<-EOT
    (logName =~ "cloudaudit.googleapis.com" OR
     logName =~ "dns.googleapis.com" OR
     logName =~ "logs/auditd" OR
     logName =~ "logs/winevt" OR
     resource.type = "cloud_run_revision" OR
     resource.type = "http_external_lb_rule")
  EOT

  unique_writer_identity = true
}

# --------------------------------------------------------------------------------------------------
# 3. Storage Bucket IAM: Grant Sink Service Account Object Creator Permissions
# --------------------------------------------------------------------------------------------------
resource "google_storage_bucket_iam_member" "sink_storage_creator" {
  bucket = google_storage_bucket.audit_log_archive_bucket.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.retention_archive_sink.writer_identity
}
