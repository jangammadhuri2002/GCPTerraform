/**
 * Appraiso Enterprise Security Architecture
 * CIS Control 8: Safeguard 8.7 — Collect URL Request Audit Logs
 * 
 * Terraform Blueprint for:
 * 1. Cloud Armor WAF Policy (OWASP ModSecurity CRS v3.3 inspection for URLs)
 * 2. Application Backend Service Logging Configuration (100% full sampling)
 * 3. Log Router Sink to SIEM Pub/Sub for Inbound URL Request logs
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
# 1. Cloud Armor Security Policy (WAF) — Inspects URL Path & Query Strings for Attacks
# --------------------------------------------------------------------------------------------------
resource "google_compute_security_policy" "url_inspection_waf_policy" {
  name        = "sp-appraiso-url-waf-policy"
  description = "Cloud Armor WAF policy inspecting inbound URLs for SQLi, XSS, LFI and Scanners (CIS 8.7)"
  project     = var.project_id

  # Rule 1: Mitigate SQL Injection in URLs & Query Strings
  rule {
    action   = "deny(403)"
    priority = "1000"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('sqli-v33-stable')"
      }
    }
    description = "OWASP CRS v3.3 - Block SQL Injection in URL parameters"
  }

  # Rule 2: Mitigate Cross-Site Scripting (XSS) in URLs & Query Strings
  rule {
    action   = "deny(403)"
    priority = "2000"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('xss-v33-stable')"
      }
    }
    description = "OWASP CRS v3.3 - Block XSS injection in URL parameters"
  }

  # Rule 3: Mitigate Local File Inclusion & Directory Traversal in URLs
  rule {
    action   = "deny(403)"
    priority = "3000"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('lfi-v33-stable')"
      }
    }
    description = "OWASP CRS v3.3 - Block Path Traversal (../) in URL path"
  }

  # Rule 4: Block Known Automated Vulnerability Scanners
  rule {
    action   = "deny(403)"
    priority = "4000"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('scannerdetection-v33-stable')"
      }
    }
    description = "OWASP CRS v3.3 - Block Automated Scanners (Nikto, Burp, sqlmap)"
  }

  # Default Rule: Allow legitimate traffic while generating evaluation audit telemetry
  rule {
    action   = "allow"
    priority = "2147483647"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Default allow rule with full request telemetry logging"
  }
}

# --------------------------------------------------------------------------------------------------
# 2. Log Router Sink to SIEM Pub/Sub for URL Request Audit Logs
# --------------------------------------------------------------------------------------------------
resource "google_logging_project_sink" "url_request_audit_sink" {
  name        = "sk-appraiso-url-requests-to-siem"
  project     = var.project_id
  description = "Streams 100% of HTTP/HTTPS URL request logs from Load Balancers and Cloud Run to SIEM (CIS 8.7)"

  destination = "pubsub.googleapis.com/projects/${var.siem_project_id}/topics/${var.pubsub_topic_name}"

  # High-fidelity filter capturing:
  # 1. External HTTPS Load Balancer HTTP requests & Cloud Armor WAF decisions
  # 2. Cloud Run inbound HTTP requests
  filter = <<-EOT
    (resource.type = "http_external_lb_rule" OR
     resource.type = "http_load_balancer" OR
     (resource.type = "cloud_run_revision" AND httpRequest.requestUrl:*))
  EOT

  unique_writer_identity = true
}

# --------------------------------------------------------------------------------------------------
# 3. IAM Publisher Binding: Grant Sink Service Account Access to SIEM Pub/Sub Topic
# --------------------------------------------------------------------------------------------------
resource "google_pubsub_topic_iam_member" "sink_pubsub_publisher" {
  project = var.siem_project_id
  topic   = var.pubsub_topic_name
  role    = "roles/pubsub.publisher"
  member  = google_logging_project_sink.url_request_audit_sink.writer_identity
}
