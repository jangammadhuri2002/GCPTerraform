# ==========================================
# Cloud SQL (SQL Server 2019 Standard - Private IP Only)
# ==========================================
resource "google_sql_database_instance" "sql_server" {
  name                = "msxi-${var.env}-sql"
  database_version    = "SQLSERVER_2019_STANDARD"
  region              = var.region
  deletion_protection = true

  settings {
    tier              = "db-custom-2-7680"
    availability_type = "ZONAL"
    disk_autoresize   = true

    ip_configuration {
      ipv4_enabled                                  = false # No Public IP
      private_network                               = google_compute_network.vpc.id
      enable_private_path_for_google_cloud_services = true
      ssl_mode                                      = "ENCRYPTED_ONLY"
    }

    backup_configuration {
      enabled = true
    }
  }

  depends_on = [google_service_networking_connection.psa_connection]
}

output "cloudsql_private_ip" {
  description = "Private IP address of the Cloud SQL SQL Server instance"
  value       = google_sql_database_instance.sql_server.private_ip_address
}

output "cloudsql_connection_name" {
  description = "Connection name of the Cloud SQL instance"
  value       = google_sql_database_instance.sql_server.connection_name
}
