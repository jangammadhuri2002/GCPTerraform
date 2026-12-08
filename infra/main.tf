terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  vpc_name    = "msxi-${var.env}-vpc"
  subnet_name = "msxi-${var.env}-subnet"
  subnet_cidr = "172.23.${var.x_octet}.0/24"
  psa_cidr    = "172.23.${var.x_octet + 2}.0"
  qdrant_ip   = "172.23.${var.x_octet}.10"
}

# ==========================================
# 1. VPC & Active Subnet (with Private Google Access)
# ==========================================
resource "google_compute_network" "vpc" {
  name                    = local.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "active_subnet" {
  name                     = local.subnet_name
  ip_cidr_range            = local.subnet_cidr
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true # Enables private access to GCS, Vertex AI, Secret Manager, Logging
}

# ==========================================
# 2. Cloud Router & Cloud NAT (Outbound Only for VM)
# ==========================================
resource "google_compute_router" "router" {
  name    = "msxi-${var.env}-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "msxi-${var.env}-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.active_subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

# ==========================================
# 3. Private Service Access (PSA) for Cloud SQL
# ==========================================
resource "google_compute_global_address" "psa_range" {
  name          = "msxi-${var.env}-psa-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  address       = local.psa_cidr
  prefix_length = 24
  network       = google_compute_network.vpc.id
}

resource "google_service_networking_connection" "psa_connection" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.psa_range.name]
}

# ==========================================
# 4. Service Accounts & IAM Roles
# ==========================================
resource "google_service_account" "worker_sa" {
  account_id   = "worker-sa"
  display_name = "Appraiso AI Worker SA"
}

resource "google_service_account" "qdrant_sa" {
  account_id   = "qdrant-sa"
  display_name = "Qdrant Vector DB VM SA"
}

resource "google_service_account" "pubsub_invoker_sa" {
  account_id   = "pubsub-invoker-sa"
  display_name = "Pub/Sub Cloud Run Invoker SA"
}

locals {
  worker_roles = [
    "roles/cloudsql.client",              # Connect to Cloud SQL
    "roles/secretmanager.secretAccessor", # Read DB, Qdrant & Vertex secrets
    "roles/aiplatform.user",              # Call Vertex AI (Gemini & Embeddings)
    "roles/storage.objectAdmin",          # Read/Write GCS evidence & guide docs
    "roles/logging.logWriter",            # Write Cloud Logging
    "roles/monitoring.metricWriter"       # Write Cloud Monitoring metrics
  ]
  qdrant_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ]
}

resource "google_project_iam_member" "worker_iam" {
  for_each = toset(local.worker_roles)
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.worker_sa.email}"
}

resource "google_project_iam_member" "qdrant_iam" {
  for_each = toset(local.qdrant_roles)
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.qdrant_sa.email}"
}

# ==========================================
# 5. GCS Bucket (Evidence & Guide Documents)
# ==========================================
resource "google_storage_bucket" "appraiso_bucket" {
  name                        = "appraiso-${var.env}-evidence-${var.project_id}"
  location                    = var.region
  uniform_bucket_level_access = true
}

# ==========================================
# 6. Secret Manager Secrets (Runtime Config)
# ==========================================
locals {
  secret_names = [
    "DB_DATABASE",
    "USER",
    "PASSWORD",
    "CONNECTION_TIMEOUT_MS",
    "DB_REQUEST_TIMEOUT_MS",
    "QDRANT_HOST",
    "QDRANT_API_KEY",
    "APPRAISO_COLLECTION",
    "GOOGLE_VERTEX_LOCATION",
    "MODEL_NAME"
  ]
}

resource "google_secret_manager_secret" "worker_secrets" {
  for_each  = toset(local.secret_names)
  secret_id = each.value

  replication {
    auto {}
  }
}



# ==========================================
# 8. Firewall Rules
# ==========================================
resource "google_compute_firewall" "allow_worker_to_qdrant" {
  name    = "allow-worker-to-qdrant"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["6333"]
  }

  source_ranges = [local.subnet_cidr]
  target_tags   = ["msxi-qdrant"]
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "allow-iap-ssh-to-qdrant"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["msxi-qdrant"]
}

# ==========================================
# 9. Cloud Run Worker Service (Worker Mode + Direct VPC Egress)
# ==========================================
resource "google_cloud_run_v2_service" "worker_service" {
  name     = "appraiso-ai-worker-${var.env}"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_INTERNAL_ONLY"

  template {
    service_account = google_service_account.worker_sa.email
    timeout         = "3600s"

    vpc_access {
      network_interfaces {
        network    = google_compute_network.vpc.id
        subnetwork = google_compute_subnetwork.active_subnet.id
      }
      egress = "ALL_TRAFFIC"
    }

    containers {
      image = var.worker_image

      env {
        name  = "APP_MODE"
        value = "worker"
      }
      env {
        name  = "GCP_PROJECT_ID"
        value = var.project_id
      }
    }
  }

  depends_on = [
    google_compute_instance.qdrant_vm,
    google_service_networking_connection.psa_connection
  ]
}

# Allow Pub/Sub Invoker SA to call the Cloud Run Worker Service
resource "google_cloud_run_v2_service_iam_member" "pubsub_invoker" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.worker_service.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.pubsub_invoker_sa.email}"
}

# ==========================================
# 10. Pub/Sub Topic & Authenticated Push Subscription
# ==========================================
resource "google_pubsub_topic" "analysis_topic" {
  name = "appraiso-ai-analysis-${var.env}"
}

resource "google_pubsub_subscription" "analysis_push_sub" {
  name  = "appraiso-ai-analysis-push-${var.env}"
  topic = google_pubsub_topic.analysis_topic.id

  ack_deadline_seconds = 600

  push_config {
    push_endpoint = "${google_cloud_run_v2_service.worker_service.uri}/sub-analyze"

    oidc_token {
      service_account_email = google_service_account.pubsub_invoker_sa.email
    }
  }

  depends_on = [google_cloud_run_v2_service_iam_member.pubsub_invoker]
}
