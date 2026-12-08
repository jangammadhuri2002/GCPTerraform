# ==============================================================================
# Appraiso CIS Safeguard 8.5: Centralized Multi-Project Log Aggregation
# Provisions Cross-Project GCP Log Sinks with High-Fidelity 13 Security Filters
# Target Destinations: MSXI LevelBlue Pub/Sub Topic or Central Security Project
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

# 1. High-Fidelity Security Audit Filter (13 Categories)
locals {
  security_audit_filter = <<-EOT
    logName:"/logs/cloudaudit.googleapis.com%2Factivity"
    OR logName:"/logs/cloudaudit.googleapis.com%2Fsystem_event"
    OR logName:"/logs/cloudaudit.googleapis.com%2Fpolicy"
    OR (logName:"/logs/cloudaudit.googleapis.com%2Fdata_access" AND (
        protoPayload.serviceName="storage.googleapis.com"
        OR protoPayload.serviceName="sqladmin.googleapis.com"
        OR protoPayload.serviceName="secretmanager.googleapis.com"
        OR protoPayload.serviceName="iam.googleapis.com"
        OR protoPayload.serviceName="aiplatform.googleapis.com"
        OR protoPayload.serviceName="run.googleapis.com"
        OR protoPayload.serviceName="pubsub.googleapis.com"
    ))
    OR (resource.type="http_load_balancer" AND jsonPayload.enforcedSecurityPolicy.action="DENY")
    OR protoPayload.methodName:"compute.firewalls"
  EOT
}

# 2. Centralized Log Sinks for Each Appraiso Project (DEV, UAT, PROD)
resource "google_logging_project_sink" "central_security_sink" {
  for_each = toset(var.workload_project_ids)

  project                = each.value
  name                   = var.sink_name
  destination            = var.central_destination_uri
  filter                 = local.security_audit_filter
  unique_writer_identity = true

  description = "CIS 8.5 Centralized Audit Log Sink routing to SecOps Central Repository / LevelBlue SIEM"
}

# 3. Grant Pub/Sub Publisher Role to the Sink Writer Identity (When destination is Pub/Sub)
# (If destination is a Pub/Sub topic in MSXI Central Project)
resource "google_pubsub_topic_iam_member" "sink_pubsub_publisher" {
  for_each = var.is_pubsub_destination ? toset(var.workload_project_ids) : []

  project = var.central_project_id
  topic   = var.pubsub_topic_name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.central_security_sink[each.value].writer_identity
}
