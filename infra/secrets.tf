# ==============================================================================
# APPRAISO SECRETS MANAGEMENT & RESTRICTION (CIS 3.3, 3.4, 3.7, 3.11, 5.4, 16.11)
# Category ID: DC-08 (Runtime Secrets, Keys & Credentials - Tier: Restricted)
# ==============================================================================

# 1. Enable Secret Manager API
resource "google_project_service" "secretmanager" {
  project            = var.project_id
  service            = "secretmanager.googleapis.com"
  disable_on_destroy = false
}

# Local definitions for all canonical Appraiso secrets
locals {
  appraiso_secrets = {
    "appraiso-db-credentials" = {
      description = "Cloud SQL SQL Server Database Master & Application Credentials"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "qdrant-api-key" = {
      description = "Qdrant Vector Database Cluster Authentication API Key"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "mailgun-api-key" = {
      description = "Mailgun REST API Email Dispatch Key"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "entra-id-client-secret" = {
      description = "Microsoft Azure Entra ID OIDC SSO Client Secret"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "firebase-admin-sa-key" = {
      description = "Firebase / Google Identity Platform Admin Private Key"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "gcs-signed-url-key" = {
      description = "GCS Evidence Upload V4 Signed URL Key (signBlob)"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "recaptcha-enterprise-key" = {
      description = "Cloud Armor WAF / reCAPTCHA Enterprise Secret Key"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "dlp-crypto-surrogate-key" = {
      description = "Sensitive Data Protection (Cloud DLP) Crypto Hash Surrogate Key"
      consumer    = "serviceAccount:service-${data.google_project.current.number}@dlp-api.iam.gserviceaccount.com"
    }
    "pubsub-oidc-secret" = {
      description = "Pub/Sub Push Subscription OIDC Token Signing Verification Secret"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
    "appraiso-jwt-session-secret" = {
      description = "Appraiso Backend User Session JWT Signing Key"
      consumer    = "serviceAccount:appraiso-backend-${var.environment}@${var.project_id}.iam.gserviceaccount.com"
    }
  }
}

# Pub/Sub Topic for CIS 1.11 / CIS 3.4 Automated Secret Rotation Notifications
resource "google_pubsub_topic" "secret_rotation" {
  project = var.project_id
  name    = "appraiso-secret-rotation-topic-${var.environment}"
}

# 2. Secret Manager Resources with CIS 3.7 Classification & 90-Day Rotation
resource "google_secret_manager_secret" "appraiso_secrets" {
  for_each  = local.appraiso_secrets
  project   = var.project_id
  secret_id = "${each.key}-${var.environment}"

  replication {
    auto {}
  }

  # CIS 1.11 / CIS 3.4: 90-Day Rotation Schedule (7776000s = 90 days)
  rotation {
    rotation_period = "7776000s"
  }

  topics {
    name = google_pubsub_topic.secret_rotation.id
  }

  # CIS 3.2 & CIS 3.7: Technical Data Inventory & Classification Labels
  labels = {
    environment         = var.environment
    category_id         = "dc-08"
    classification_tier = "restricted"
    data_class          = "restricted"
    cis_control_scope   = "cis-3-data-protection"
    managed_by          = "terraform"
  }

  depends_on = [google_project_service.secretmanager]
}

# 3. CIS 3.3: Least-Privilege IAM Access Policy (0 Project-Wide Secret Admin)
resource "google_secret_manager_secret_iam_member" "secret_accessors" {
  for_each  = local.appraiso_secrets
  project   = var.project_id
  secret_id = google_secret_manager_secret.appraiso_secrets[each.key].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = each.value.consumer

  depends_on = [google_secret_manager_secret.appraiso_secrets]
}
