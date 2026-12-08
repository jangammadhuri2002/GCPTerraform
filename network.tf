# 1. VPC & Subnet (with Private Google Access)
resource "google_compute_network" "vpc" {
  name                    = local.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "active_subnet" {
  name                     = local.subnet_name
  ip_cidr_range            = local.subnet_cidr
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true
}

# 2. Cloud Router & Cloud NAT (for outbound Docker/OS updates)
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

# 3. Firewall Rules
resource "google_compute_firewall" "allow_subnet_to_qdrant" {
  name    = "allow-subnet-to-qdrant"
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
