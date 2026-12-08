# ==============================================================================
# MSXI LevelBlue SIEM GCP Sensor Integration & CIS 8.2 Baseline
# Milestone M13 & CIS Critical Security Controls v8.1 (IG3)
# ==============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0"
    }
  }
}

locals {
  logging_project = var.central_logging_project_id != "" ? var.central_logging_project_id : var.appraiso_project_id
}

# ------------------------------------------------------------------------------
# PREREQUISITE 6: ENABLE DATA ACCESS AUDIT LOGS ACROSS 7 SERVICES
# ------------------------------------------------------------------------------

# Services requiring DATA_READ and DATA_WRITE
resource "google_project_iam_audit_config" "appraiso_read_write_audit" {
  for_each = toset([
    "storage.googleapis.com",       # Vehicle Evidence Media (DC-01)
    "sqladmin.googleapis.com",      # Appraisal SQL DB (DC-04, DC-02 PII)
    "secretmanager.googleapis.com", # Appraiso Secrets & Keys (DC-08)
    "aiplatform.googleapis.com",    # Vertex AI Multimodal Gemini Inferences
    "pubsub.googleapis.com"         # Pipeline Messaging
  ])

  project = var.appraiso_project_id
  service = each.value

  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

# Services requiring DATA_READ only
resource "google_project_iam_audit_config" "appraiso_read_audit" {
  for_each = toset([
    "run.googleapis.com",             # Cloud Run API Invocations (DC-10)
    "artifactregistry.googleapis.com" # Container Image Pulls
  ])

  project = var.appraiso_project_id
  service = each.value

  audit_log_config {
    log_type = "DATA_READ"
  }
}

# ------------------------------------------------------------------------------
# PREREQUISITE 3: PUB/SUB TOPIC & PULL SUBSCRIPTION (DEAD-LETTER ENABLED)
# ------------------------------------------------------------------------------

# Dead-letter topic for undeliverable messages
resource "google_pubsub_topic" "dead_letter_topic" {
  project = local.logging_project
  name    = "${var.pubsub_topic_name}-dead-letter"
}

# Primary Pub/Sub Topic for LevelBlue Ingestion
resource "google_pubsub_topic" "levelblue_topic" {
  project = local.logging_project
  name    = var.pubsub_topic_name
}

# Pull Subscription with 7-Day Retention & 600s Ack Deadline
resource "google_pubsub_subscription" "levelblue_pull_subscription" {
  project = local.logging_project
  name    = var.pubsub_subscription_name
  topic   = google_pubsub_topic.levelblue_topic.name

  # Prerequisite 3: 7 Days Minimum Retention Buffer (604800s)
  message_retention_duration = "604800s"
  retain_acked_messages      = false

  # Prerequisite 3: 600s Minimum Ack Deadline for large log bursts
  ack_deadline_seconds = 600

  # Prerequisite 3: Never expire while LevelBlue integration is active
  expiration_policy {
    ttl = ""
  }

  # Prerequisite 3: Dead-letter policy to prevent malformed log blocking
  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dead_letter_topic.id
    max_delivery_attempts = 5
  }
}

# ------------------------------------------------------------------------------
# PREREQUISITE 2: AGGREGATED LOG SINK (LEVELBLUE INCLUSION FILTER)
# ------------------------------------------------------------------------------

resource "google_logging_project_sink" "levelblue_sink" {
  project                = var.appraiso_project_id
  name                   = var.sink_name
  destination            = "pubsub.googleapis.com/${google_pubsub_topic.levelblue_topic.id}"
  unique_writer_identity = true

  # Section 5 exact LevelBlue inclusion filter
  filter = <<-EOT
    logName:"cloudaudit.googleapis.com/activity" OR
    logName:"cloudaudit.googleapis.com/data_access" OR
    logName:"cloudaudit.googleapis.com/system_event" OR
    logName:"cloudaudit.googleapis.com/policy" OR
    logName:"compute.googleapis.com/vpc_flows" OR
    logName:"compute.googleapis.com/firewall" OR
    resource.type="http_load_balancer" OR
    resource.type="cloud_run_revision" OR
    resource.type="cloudsql_database" OR
    logName:"identitytoolkit.googleapis.com" OR
    logName:"securitycenter.googleapis.com/findings" OR
    serviceName="secretmanager.googleapis.com" OR
    (logName=~"syslog" OR logName=~"auth")
  EOT
}

# Grant Sink Writer Service Account Pub/Sub Publisher on the Destination Topic
resource "google_pubsub_topic_iam_member" "sink_publisher" {
  project = local.logging_project
  topic   = google_pubsub_topic.levelblue_topic.name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.levelblue_sink.writer_identity
}

# ------------------------------------------------------------------------------
# PREREQUISITE 4: LEVELBLUE SENSOR SERVICE ACCOUNT (LEAST PRIVILEGE)
# ------------------------------------------------------------------------------

resource "google_service_account" "levelblue_sensor_sa" {
  project      = local.logging_project
  account_id   = "levelblue-sensor-subscriber"
  display_name = "LevelBlue USM Sensor Pub/Sub Subscriber Service Account"
}

# Grant Pub/Sub Subscriber role ONLY on the pull subscription (Least Privilege)
resource "google_pubsub_subscription_iam_member" "sensor_subscriber" {
  project      = local.logging_project
  subscription = google_pubsub_subscription.levelblue_pull_subscription.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.levelblue_sensor_sa.email}"
}
