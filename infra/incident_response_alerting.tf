# ==============================================================================
# CIS CONTROL 17: ENTERPRISE INCIDENT DISPATCH & REAL-TIME SECURITY ROUTING
# Appraiso / MSX International · GCP Project: newaiproject-510015
# Automatically detects CIS security standard violations, attacks, and vulnerabilities,
# and instantly routes incidents to designated personnel and Teams channels.
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. SPECIALIZED ALERTING & NOTIFICATION CHANNELS (CIS 17.1 & 17.2)
# ------------------------------------------------------------------------------

# Channel 1: Primary Incident Commander (Head of Cloud Security)
resource "google_monitoring_notification_channel" "primary_ir_lead_channel" {
  project      = var.project_id
  display_name = "CIS 17.1: Primary IR Lead (Head of Cloud Security)"
  type         = "email"

  labels = {
    email_address = var.critical_incident_recipient_email
  }

  user_labels = {
    role              = "incident-commander"
    tier              = "tier-1-security"
    cis_control_scope = "cis-17-incident-response"
  }
}

# Channel 2: Deputy Incident Commander & Infrastructure Lead (Lead DevOps Engineer)
resource "google_monitoring_notification_channel" "backup_ir_lead_channel" {
  project      = var.project_id
  display_name = "CIS 17.1: Backup IR Lead / Infra Lead (Lead DevOps Engineer)"
  type         = "email"

  labels = {
    email_address = "devops-oncall@appraiso.com"
  }

  user_labels = {
    role              = "deputy-commander"
    tier              = "tier-1-infrastructure"
    cis_control_scope = "cis-17-incident-response"
  }
}

# Channel 3: Backend Application Developer (Data & API Logic)
resource "google_monitoring_notification_channel" "backend_dev_channel" {
  project      = var.project_id
  display_name = "CIS 17.2: Backend Application Developer (Data & API Lead)"
  type         = "email"

  labels = {
    email_address = "dev-alerts@appraiso.com"
  }

  user_labels = {
    role              = "application-data-lead"
    tier              = "tier-2-application"
    cis_control_scope = "cis-17-incident-response"
  }
}

# Channel 4: Microsoft Teams Security Incident Bridge Channel
resource "google_monitoring_notification_channel" "teams_incident_webhook" {
  project      = var.project_id
  display_name = "CIS 17.2: MS Teams Intake (#appraiso-cloud-incidents)"
  type         = "webhook_tokenauth"

  labels = {
    url = "https://outlook.office.com/webhook/appraiso-incidents-placeholder"
  }

  user_labels = {
    intake_channel    = "microsoft-teams-webhook"
    cis_control_scope = "cis-17-incident-response"
  }
}

# ------------------------------------------------------------------------------
# 2. COMPLIANCE & SECURITY INCIDENT DETECTION METRICS (CIS Benchmarks & NIST)
# ------------------------------------------------------------------------------

# Metric 1: CIS 5.4 - Unauthorized IAM Key Creation / Token Leak (NIST: Improper Usage)
resource "google_logging_metric" "iam_key_anomaly_metric" {
  project = var.project_id
  name    = "cis17_iam_key_creation_incident"
  filter  = "protoPayload.methodName=\"google.iam.admin.v1.CreateServiceAccountKey\" OR protoPayload.methodName=\"google.iam.admin.v1.UploadServiceAccountKey\""

  metric_descriptor {
    metric_kind  = "DELTA"
    value_type   = "INT64"
    display_name = "CIS 17 Security Incident: Service Account Key Generated"
  }
}

# Metric 2: CIS 3.1 & 3.3 - Public Storage Bucket Exposure / PAP Disabled (NIST: System Exposure)
resource "google_logging_metric" "storage_public_exposure_metric" {
  project = var.project_id
  name    = "cis17_storage_public_exposure_incident"
  filter  = "protoPayload.methodName=\"storage.setIamPermissions\" AND protoPayload.serviceData.policyDelta.bindingDeltas.action=\"ADD\" AND (protoPayload.serviceData.policyDelta.bindingDeltas.member=\"allUsers\" OR protoPayload.serviceData.policyDelta.bindingDeltas.member=\"allAuthenticatedUsers\")"

  metric_descriptor {
    metric_kind  = "DELTA"
    value_type   = "INT64"
    display_name = "CIS 17 Violation: Storage Bucket Publicly Exposed (allUsers)"
  }
}

# Metric 3: CIS 11.1 & 3.14 - Mass Evidence Deletion / Tampering (NIST: Information Impact)
resource "google_logging_metric" "storage_tamper_incident_metric" {
  project = var.project_id
  name    = "cis17_storage_evidence_tamper_incident"
  filter  = "resource.type=\"gcs_bucket\" AND (protoPayload.methodName=\"storage.objects.delete\" OR protoPayload.methodName=\"storage.buckets.delete\")"

  metric_descriptor {
    metric_kind  = "DELTA"
    value_type   = "INT64"
    display_name = "CIS 17 Anomaly: GCS Evidence Media Deleted in Bulk"
  }
}

# Metric 4: CIS 8.2 & 8.9 - Security Log Sink Deletion / Disable Tampering (NIST: Attack Obfuscation)
resource "google_logging_metric" "audit_sink_tamper_metric" {
  project = var.project_id
  name    = "cis17_audit_log_sink_tamper_incident"
  filter  = "protoPayload.methodName=\"google.logging.v2.ConfigServiceV2.DeleteSink\" OR protoPayload.methodName=\"google.logging.v2.ConfigServiceV2.UpdateSink\""

  metric_descriptor {
    metric_kind  = "DELTA"
    value_type   = "INT64"
    display_name = "CIS 17 Critical Incident: Audit Log Sink Tampered or Deleted"
  }
}

# Metric 5: CIS 7.1 - Critical CVE or Security Command Center Threat Finding
resource "google_logging_metric" "critical_threat_finding_metric" {
  project = var.project_id
  name    = "cis17_scc_critical_vulnerability_incident"
  filter  = "resource.type=\"security_center_finding\" AND (jsonPayload.finding.severity=\"CRITICAL\" OR jsonPayload.finding.category=\"MALWARE\" OR jsonPayload.finding.category=\"CONTAINER_ESCAPE\")"

  metric_descriptor {
    metric_kind  = "DELTA"
    value_type   = "INT64"
    display_name = "CIS 17 Security Incident: Critical Vulnerability / Active Malware"
  }
}

# ------------------------------------------------------------------------------
# 3. REAL-TIME INCIDENT ALERT POLICIES (Auto-Dispatches to Roles & Teams)
# ------------------------------------------------------------------------------

# POLICY A: Critical Breach / Threat Active / IAM Anomaly (P1 - High Urgency)
# Routed to: Head of Cloud Security + Lead DevOps + MS Teams Security Channel
resource "google_monitoring_alert_policy" "critical_security_incident_policy" {
  project      = var.project_id
  display_name = "CIS 17.1 [P1-CRITICAL]: Security Violation or IAM Key Generated Outside CI/CD"
  combiner     = "OR"

  conditions {
    display_name = "Service Account Key Generated or SCC Critical Malware Triggered"
    condition_threshold {
      filter          = "resource.type = \"logging_sink\" AND (metric.type = \"logging.googleapis.com/user/${google_logging_metric.iam_key_anomaly_metric.name}\" OR metric.type = \"logging.googleapis.com/user/${google_logging_metric.critical_threat_finding_metric.name}\")"
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.primary_ir_lead_channel.name,
    google_monitoring_notification_channel.backup_ir_lead_channel.name,
    google_monitoring_notification_channel.teams_incident_webhook.name
  ]

  alert_strategy {
    auto_close = "1800s" # 30 mins
  }

  documentation {
    content   = "🚨 **CRITICAL SECURITY INCIDENT DETECTED (CIS 17.1)**\n\n- **Trigger:** Unauthorized IAM service account key creation or active Critical Malware finding.\n- **Action:** Head of Cloud Security must isolate the compromised principal and revoke WIF pool session if unauthorized per POL-SEC-CIS-17.1."
    mime_type = "text/markdown"
  }
}

# POLICY B: Public Data Exposure Violation (CIS 3.1 & CIS 17 Violation)
# Routed to: Head of Cloud Security + Lead DevOps + MS Teams Security Channel
resource "google_monitoring_alert_policy" "public_data_exposure_policy" {
  project      = var.project_id
  display_name = "CIS 17.1 [P1-CRITICAL]: Public Data Exposure Violation (allUsers Added to GCS)"
  combiner     = "OR"

  conditions {
    display_name = "Public Storage IAM Permission Added"
    condition_threshold {
      filter          = "resource.type = \"logging_sink\" AND metric.type = \"logging.googleapis.com/user/${google_logging_metric.storage_public_exposure_metric.name}\""
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.primary_ir_lead_channel.name,
    google_monitoring_notification_channel.backup_ir_lead_channel.name,
    google_monitoring_notification_channel.teams_incident_webhook.name
  ]

  alert_strategy {
    auto_close = "1800s"
  }

  documentation {
    content   = "🚨 **COMPLIANCE VIOLATION (CIS 3.1 / 17.1)**\n\n- **Violation:** A Storage Bucket was granted public access (`allUsers` or `allAuthenticatedUsers`).\n- **Action:** Immediate revocation required to prevent dealer valuation & evidence leakage. Enforce `public_access_prevention = enforced`."
    mime_type = "text/markdown"
  }
}

# POLICY C: Audit Log Sink Tampering (CIS 8.2 & CIS 17 Violation)
# Routed to: Head of Cloud Security + Lead DevOps + MS Teams
resource "google_monitoring_alert_policy" "audit_log_tamper_policy" {
  project      = var.project_id
  display_name = "CIS 17.1 [P1-CRITICAL]: Audit Trail Defense Evasion (Log Sink Altered or Deleted)"
  combiner     = "OR"

  conditions {
    display_name = "Log Sink Deletion or Filter Modification"
    condition_threshold {
      filter          = "resource.type = \"logging_sink\" AND metric.type = \"logging.googleapis.com/user/${google_logging_metric.audit_sink_tamper_metric.name}\""
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.primary_ir_lead_channel.name,
    google_monitoring_notification_channel.backup_ir_lead_channel.name,
    google_monitoring_notification_channel.teams_incident_webhook.name
  ]

  alert_strategy {
    auto_close = "1800s"
  }

  documentation {
    content   = "🚨 **DEFENSE EVASION DETECTED (CIS 8 / CIS 17)**\n\n- **Event:** A centralized audit log sink was deleted or modified.\n- **Action:** Investigate admin caller principal immediately. Potential adversary attempting to blind telemetry."
    mime_type = "text/markdown"
  }
}

# POLICY D: Mass Evidence Purge / Ransomware Detection (CIS 11.1 & CIS 17)
# Routed to: Head of Cloud Security + Lead DevOps + Teams
resource "google_monitoring_alert_policy" "storage_evidence_tamper_policy" {
  project      = var.project_id
  display_name = "CIS 17.1 [P1-HIGH]: Bulk Deletion in Evidence Buckets (>5 Deletes/min)"
  combiner     = "OR"

  conditions {
    display_name = "GCS Evidence Media Deleted in Bulk"
    condition_threshold {
      filter          = "resource.type = \"gcs_bucket\" AND metric.type = \"logging.googleapis.com/user/${google_logging_metric.storage_tamper_incident_metric.name}\""
      duration        = "60s"
      comparison      = "COMPARISON_GT"
      threshold_value = 5

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.primary_ir_lead_channel.name,
    google_monitoring_notification_channel.backup_ir_lead_channel.name,
    google_monitoring_notification_channel.teams_incident_webhook.name
  ]

  alert_strategy {
    auto_close = "3600s"
  }

  documentation {
    content   = "⚠️ **DATA INTEGRITY ALERT (CIS 11 / CIS 17)**\n\n- **Event:** Abnormal deletion spike in appraisal evidence buckets.\n- **Action:** Lead DevOps Engineer must verify 7-day Soft Delete retention and lock buckets."
    mime_type = "text/markdown"
  }
}

# POLICY E: Platform Outage & Cloud Run 5xx Spike (CIS 17.2 Availability)
# Routed to: Lead DevOps + Backend Application Developer + MS Teams
resource "google_monitoring_alert_policy" "cloud_run_service_outage_policy" {
  project      = var.project_id
  display_name = "CIS 17.2 [P2-OUTAGE]: Cloud Run Backend API 5xx Error Rate Spike"
  combiner     = "OR"

  conditions {
    display_name = "Cloud Run HTTP 5xx Response Spike (>10 requests in 2 min)"
    condition_threshold {
      filter          = "resource.type = \"cloud_run_revision\" AND metric.type = \"run.googleapis.com/request_count\" AND metric.labels.response_code_class = \"5xx\""
      duration        = "120s"
      comparison      = "COMPARISON_GT"
      threshold_value = 10

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.backup_ir_lead_channel.name,
    google_monitoring_notification_channel.backend_dev_channel.name,
    google_monitoring_notification_channel.teams_incident_webhook.name
  ]

  alert_strategy {
    auto_close = "1800s"
  }

  documentation {
    content   = "⚠️ **PLATFORM OUTAGE ALERT (CIS 17.2)**\n\n- **Event:** Cloud Run backend service is failing dealership API requests.\n- **Action:** DevOps and Backend Application Developer must inspect Cloud Run container logs and Cloud SQL connection health."
    mime_type = "text/markdown"
  }
}
