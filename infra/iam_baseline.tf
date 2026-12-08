# ==============================================================================
# CIS CONTROL 5: ACCOUNT & IAM BASELINE FOR NEW PROJECT (CIS 5.1 & 5.4)
# Least-Privilege Role Bindings, Service Accounts, and Identity Platform Enablement
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. ENABLE REQUIRED IDENTITY & SECURITY APIS
# ------------------------------------------------------------------------------
resource "google_project_service" "identity_platform_api" {
  project                    = var.project_id
  service                    = "identityplatform.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "firebase_api" {
  project                    = var.project_id
  service                    = "firebase.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "cloudasset_api" {
  project                    = var.project_id
  service                    = "cloudasset.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

# ------------------------------------------------------------------------------
# 2. ROLE DEFINITIONS FOR CLOUD / DEVOPS ENGINEERS
# Avoids primitive "roles/editor" or "roles/owner". Grants granular service access.
# ------------------------------------------------------------------------------
locals {
  cloud_engineer_roles = [
    "roles/compute.instanceAdmin.v1", # Manage Compute instances
    "roles/run.admin",               # Deploy & manage Cloud Run services
    "roles/container.developer",      # Deploy to GKE without cluster admin
    "roles/monitoring.viewer",        # View dashboards & metrics
    "roles/logging.viewer",           # View application & system logs
    "roles/artifactregistry.reader",  # Pull container images
    "roles/viewer"                    # Read-only project metadata
  ]

  db_engineer_roles = [
    "roles/cloudsql.client",          # Connect via Cloud SQL Auth Proxy
    "roles/cloudsql.instanceUser",    # IAM Database Authentication
    "roles/cloudsql.viewer",          # View instance status & performance
    "roles/monitoring.viewer"         # View DB performance metrics
  ]

  firebase_admin_roles = [
    "roles/firebase.admin",           # Full management of Firebase features
    "roles/firebaserules.admin",      # Manage security rules (Firestore / Storage)
    "roles/identityplatform.admin"    # Manage Identity Platform / Auth users
  ]

  security_auditor_roles = [
    "roles/iam.securityReviewer",     # Audit IAM policies & permissions
    "roles/viewer",                   # View configuration across all resources
    "roles/logging.viewer",           # Review audit trails
    "roles/cloudasset.viewer"         # Query asset inventory for CIS audits
  ]
}

# Assign Cloud Engineer roles to specified members
resource "google_project_iam_member" "cloud_engineers" {
  for_each = {
    for pair in setproduct(var.cloud_engineer_members, local.cloud_engineer_roles) :
    "${pair[0]}-${pair[1]}" => {
      member = pair[0]
      role   = pair[1]
    }
  }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

# Assign Database Engineer roles
resource "google_project_iam_member" "db_engineers" {
  for_each = {
    for pair in setproduct(var.db_engineer_members, local.db_engineer_roles) :
    "${pair[0]}-${pair[1]}" => {
      member = pair[0]
      role   = pair[1]
    }
  }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

# Assign Firebase Admin roles
resource "google_project_iam_member" "firebase_admins" {
  for_each = {
    for pair in setproduct(var.firebase_admin_members, local.firebase_admin_roles) :
    "${pair[0]}-${pair[1]}" => {
      member = pair[0]
      role   = pair[1]
    }
  }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

# Assign Security & Compliance Auditor roles
resource "google_project_iam_member" "security_auditors" {
  for_each = {
    for pair in setproduct(var.security_auditor_members, local.security_auditor_roles) :
    "${pair[0]}-${pair[1]}" => {
      member = pair[0]
      role   = pair[1]
    }
  }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

# ------------------------------------------------------------------------------
# 3. DEDICATED CI/CD SERVICE ACCOUNT (CIS 5.4 / 5.5)
# Scoped specifically for automated deployments without administrative bloat
# ------------------------------------------------------------------------------
resource "google_service_account" "cicd_deployer" {
  account_id   = "sa-cicd-deployer-${var.environment}"
  display_name = "Appraiso CI/CD Deployment SA (${var.environment})"
  description  = "Dedicated pipeline deployment identity for GitHub Actions / Cloud Build"
  project      = var.project_id
}

# Grant CI/CD SA ability to act as the runtime service account
resource "google_service_account_iam_member" "cicd_act_as_runtime" {
  service_account_id = google_service_account.appraiso_runtime.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.cicd_deployer.email}"
}

# Grant CI/CD SA deployment permissions on Cloud Run
resource "google_project_iam_member" "cicd_run_developer" {
  project = var.project_id
  role    = "roles/run.developer"
  member  = "serviceAccount:${google_service_account.cicd_deployer.email}"
}

# Grant CI/CD SA push access to Artifact Registry
resource "google_project_iam_member" "cicd_artifact_writer" {
  project = var.project_id
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.cicd_deployer.email}"
}

# ------------------------------------------------------------------------------
# 4. DESIGNATED PROJECT ADMINISTRATOR (CIS 5.4 GATEKEEPER STRATEGY)
# Dedicated admin identity for IAM role assignment authority.
# All workforce members request role grants through this designated admin identity.
# ------------------------------------------------------------------------------
locals {
  designated_admin_roles = [
    "roles/resourcemanager.projectIamAdmin", # Authority for IAM role assignments
    "roles/serviceusage.serviceUsageAdmin",  # Cloud API lifecycle management
    "roles/monitoring.admin",               # Security monitoring & alert policies
    "roles/viewer"                          # Inspection across project resources
  ]
}

resource "google_project_iam_member" "designated_project_admins" {
  for_each = {
    for pair in setproduct(var.designated_project_admin_members, local.designated_admin_roles) :
    "${pair[0]}-${pair[1]}" => {
      member = pair[0]
      role   = pair[1]
    }
  }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

