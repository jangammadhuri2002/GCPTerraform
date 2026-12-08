/**
 * Appraiso Enterprise Security Architecture
 * CIS Control 8: Safeguard 8.12 — Collect Service Provider Logs
 * 
 * Terraform Blueprint for:
 * 1. Log Router Sink streaming GCP System Events, Access Transparency, Identity Platform,
 *    STS WIF token exchanges, and Vertex AI service provider logs to SIEM Pub/Sub.
 * 2. Optional Vertex AI Data Access audit config (pending MSXI approval per Prerequisite 6).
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
# 1. Log Router Sink: Streams Cloud & Identity Service Provider Logs to LevelBlue SIEM
# --------------------------------------------------------------------------------------------------
resource "google_logging_project_sink" "service_provider_logs_sink" {
  name        = "sk-appraiso-provider-logs-to-siem"
  project     = var.project_id
  description = "Streams GCP System Events, Access Transparency, Identity Platform, STS WIF, and Vertex AI logs to SIEM (CIS 8.12)"

  destination = "pubsub.googleapis.com/projects/${var.siem_project_id}/topics/${var.pubsub_topic_name}"

  filter = <<-EOT
    (logName:"cloudaudit.googleapis.com/system_event" OR
     logName:"cloudaudit.googleapis.com/access_transparency" OR
     logName:"identitytoolkit.googleapis.com" OR
     protoPayload.serviceName="sts.googleapis.com" OR
     protoPayload.serviceName="iamcredentials.googleapis.com" OR
     protoPayload.serviceName="aiplatform.googleapis.com")
  EOT

  unique_writer_identity = true
}

# --------------------------------------------------------------------------------------------------
# 2. IAM Publisher Binding: Grant Sink Writer Identity Publish Access to SIEM Pub/Sub
# --------------------------------------------------------------------------------------------------
resource "google_pubsub_topic_iam_member" "sink_pubsub_publisher" {
  project = var.siem_project_id
  topic   = var.pubsub_topic_name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.service_provider_logs_sink.writer_identity
}
