/**
 * Appraiso Enterprise Security Architecture
 * CIS Control 8: Safeguard 8.8 — Collect Command-Line Audit Logs
 * 
 * Terraform Blueprint for:
 * 1. Log Router Sink to SIEM Pub/Sub for Linux auditd, Windows Event 4688,
 *    PowerShell ScriptBlock (4104), and Cloud Run Job command executions.
 * 2. IAM Publisher Binding to LevelBlue SIEM Pub/Sub Topic.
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
# 1. Log Router Sink: Streams Command-Line & Process Execution Telemetry to SIEM
# --------------------------------------------------------------------------------------------------
resource "google_logging_project_sink" "command_line_audit_sink" {
  name        = "sk-appraiso-cmdline-to-siem"
  project     = var.project_id
  description = "Streams OS-level command line executions (auditd, Event 4688/4104) and Cloud Run job commands to SIEM (CIS 8.8)"

  destination = "pubsub.googleapis.com/projects/${var.siem_project_id}/topics/${var.pubsub_topic_name}"

  # High-fidelity filter capturing:
  # - Linux kernel auditd logs (execve command line executions)
  # - Windows Event 4688 (Process Creation with Command Line) & Event 4104 (PowerShell ScriptBlock)
  # - Cloud Run Job command overrides
  # - GCE instance startup scripts / metadata commands
  filter = <<-EOT
    (logName =~ "logs/auditd" OR
     (logName =~ "logs/winevt" AND (jsonPayload.EventID = 4688 OR jsonPayload.EventID = 4104 OR jsonPayload.EventID = 4103)) OR
     (protoPayload.serviceName = "run.googleapis.com" AND protoPayload.methodName =~ "run.jobs.run") OR
     (protoPayload.serviceName = "compute.googleapis.com" AND protoPayload.methodName =~ "compute.instances.setMetadata"))
  EOT

  unique_writer_identity = true
}

# --------------------------------------------------------------------------------------------------
# 2. IAM Publisher Binding: Grant Sink Service Account Access to SIEM Pub/Sub Topic
# --------------------------------------------------------------------------------------------------
resource "google_pubsub_topic_iam_member" "sink_pubsub_publisher" {
  project = var.siem_project_id
  topic   = var.pubsub_topic_name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.command_line_audit_sink.writer_identity
}
