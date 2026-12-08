# 1. Qdrant Service Account
resource "google_service_account" "qdrant_sa" {
  account_id   = "qdrant-sa"
  display_name = "Qdrant Vector DB VM SA"
}

# 2. Qdrant Persistent Data Disk & VM (No Public IP)
resource "google_compute_disk" "qdrant_data" {
  name = "qdrant-data-${var.env}"
  type = "pd-balanced"
  zone = var.zone
  size = 30
}

resource "google_compute_instance" "qdrant_vm" {
  name         = "qdrant-vm-${var.env}"
  machine_type = "e2-small"
  zone         = var.zone
  tags         = ["msxi-qdrant"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 20
    }
  }

  attached_disk {
    source      = google_compute_disk.qdrant_data.id
    device_name = "qdrant-data"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.active_subnet.id
    network_ip = local.qdrant_ip
    # No access_config = No Public IP
  }

  service_account {
    email  = google_service_account.qdrant_sa.email
    scopes = ["cloud-platform"]
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    mkdir -p /var/lib/qdrant
    if ! blkid /dev/disk/by-id/google-qdrant-data; then
      mkfs.ext4 -F /dev/disk/by-id/google-qdrant-data
    fi
    mount -o discard,defaults /dev/disk/by-id/google-qdrant-data /var/lib/qdrant

    apt-get update && apt-get install -y docker.io
    systemctl enable --now docker
    docker run -d --name qdrant --restart always \
      -p 6333:6333 \
      -e QDRANT__SERVICE__API_KEY="${var.qdrant_api_key}" \
      -v /var/lib/qdrant:/qdrant/storage \
      qdrant/qdrant:latest
  EOT
}
