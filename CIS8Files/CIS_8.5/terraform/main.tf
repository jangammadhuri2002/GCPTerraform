# ==============================================================================
# Appraiso CIS Safeguard 8.5: Log Router Sink to SIEM (Cloud Pub/Sub)
# Natively extracts detailed audit logs across Cloud Run Jobs, Services, Storage,
# and Databases, routing them directly to LevelBlue SIEM with zero custom code.
# ==============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {}

# 1. Log Inclusion Filter for Detailed Audit Logs & Cloud Run Telemetry
locals {
  detailed_audit_filter = <<-EOT
    logName:"/logs/cloudaudit.googleapis.com%2Factivity"
    OR (logName:"/logs/cloudaudit.googleapis.com%2Fdata_access" AND (
        protoPayload.serviceName="storage.googleapis.com"
        OR protoPayload.serviceName="sqladmin.googleapis.com"
        OR protoPayload.serviceName="secretmanager.googleapis.com"
        OR protoPayload.serviceName="iam.googleapis.com"
        OR protoPayload.serviceName="run.googleapis.com"
        OR protoPayload.serviceName="aiplatform.googleapis.com"
    ))
    OR resource.type="cloud_run_job"
    OR resource.type="cloud_run_revision"
  EOT
}

# 2. GCP Log Router Sink (Exporting to SIEM Cloud Pub/Sub Topic)
resource "google_logging_project_sink" "siem_detailed_audit_sink" {
  for_each               = toset(var.workload_project_ids)
  project                = each.value
  name                   = var.sink_name
  destination            = "pubsub.googleapis.com/projects/${var.siem_project_id}/topics/${var.siem_topic_name}"
  filter                 = local.detailed_audit_filter
  unique_writer_identity = true

  description = "CIS 8.5: Log Router Sink streaming detailed audit telemetry to LevelBlue SIEM Pub/Sub"
}

# 3. Grant Pub/Sub Publisher Role to the Sink Writer Identity
resource "google_pubsub_topic_iam_member" "sink_pubsub_publisher" {
  for_each = toset(var.workload_project_ids)
  project  = var.siem_project_id
  topic    = var.siem_topic_name
  role     = "roles/pubsub.publisher"
  member   = google_logging_project_sink.siem_detailed_audit_sink[each.value].writer_identity
}
