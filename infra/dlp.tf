# ==============================================================================
# SENSITIVE DATA PROTECTION (SDP / CLOUD DLP) PROFILING (CIS 3.2, 3.7, 3.13)
# Automated PII Discovery and Data Profiling for Cloud Storage Buckets
# ==============================================================================

# Enable Sensitive Data Protection API
resource "google_project_service" "dlp" {
  count              = var.enable_dlp_profiling ? 1 : 0
  project            = var.project_id
  service            = "dlp.googleapis.com"
  disable_on_destroy = false
}

# Grant the Google-managed DLP Service Agent read permissions to inspect bucket objects
resource "google_storage_bucket_iam_member" "dlp_storage_reader_evidence" {
  count  = var.enable_dlp_profiling ? 1 : 0
  bucket = google_storage_bucket.evidence_bucket.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:service-${data.google_project.current.number}@dlp-api.iam.gserviceaccount.com"

  depends_on = [google_project_service.dlp]
}

resource "google_storage_bucket_iam_member" "dlp_storage_reader_quarantine" {
  count  = var.enable_dlp_profiling ? 1 : 0
  bucket = google_storage_bucket.quarantine_bucket.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:service-${data.google_project.current.number}@dlp-api.iam.gserviceaccount.com"

  depends_on = [google_project_service.dlp]
}

# 1. PII Inspect Template: Defines what sensitive data types to detect
resource "google_data_loss_prevention_inspect_template" "appraiso_pii_template" {
  count        = var.enable_dlp_profiling ? 1 : 0
  parent       = "projects/${var.project_id}/locations/${var.region}"
  description  = "Inspect template for Appraiso PII discovery (CIS 3.2, 3.7, 3.13)"
  display_name = "appraiso-pii-inspection-template-${var.environment}"

  inspect_config {
    # Automotive / Appraisal & Personal Identification Types
    info_types {
      name = "EMAIL_ADDRESS"
    }
    info_types {
      name = "PERSON_NAME"
    }
    info_types {
      name = "PHONE_NUMBER"
    }
    info_types {
      name = "STREET_ADDRESS"
    }
    info_types {
      name = "US_DRIVERS_LICENSE_NUMBER"
    }
    info_types {
      name = "US_SOCIAL_SECURITY_NUMBER"
    }
    info_types {
      name = "CREDIT_CARD_NUMBER"
    }
    info_types {
      name = "VEHICLE_IDENTIFICATION_NUMBER"
    }

    # Minimum confidence to flag a finding
    min_likelihood = "LIKELY"

    limits {
      max_findings_per_item    = 100
      max_findings_per_request = 0
    }
  }

  depends_on = [google_project_service.dlp]
}

# 2. Automated Discovery Config: Continuously scans & profiles targeted Cloud Storage Buckets
resource "google_data_loss_prevention_discovery_config" "appraiso_gcs_profiling" {
  count    = var.enable_dlp_profiling ? 1 : 0
  parent   = "projects/${var.project_id}/locations/${var.region}"
  location = var.region
  status   = "RUNNING"

  # Target 1: Profile Appraiso evidence & quarantine buckets monthly (Includes GCS exported compliance logs per CIS 3.13)
  targets {
    cloud_storage_target {
      filter {
        collection {
          include_regexes {
            patterns {
              cloud_storage_regex {
                project_id_regex  = var.project_id
                bucket_name_regex = "${var.project_id}-appraiso-(evidence|quarantine|logs)-${var.environment}"
              }
            }
          }
        }
      }

      generation_cadence {
        refresh_frequency = "UPDATE_FREQUENCY_MONTHLY"
        inspect_template_modified_cadence {}
      }
    }
  }

  # Target 2: Catch-all to explicitly NEVER profile other buckets (state, system logs)
  targets {
    cloud_storage_target {
      filter {
        others {}
      }
      generation_cadence {
        refresh_frequency = "UPDATE_FREQUENCY_NEVER"
      }
    }
  }

  # Link the PII inspection template created above
  inspect_templates = [
    google_data_loss_prevention_inspect_template.appraiso_pii_template[0].id
  ]

  # Profiles are stored natively in GCP Sensitive Data Protection console & findings dashboard
  depends_on = [
    google_project_service.dlp,
    google_storage_bucket_iam_member.dlp_storage_reader_evidence,
    google_storage_bucket_iam_member.dlp_storage_reader_quarantine
  ]
}
