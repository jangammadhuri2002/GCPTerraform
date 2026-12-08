# ==============================================================================
# CIS CONTROL 7.1 & 7.3: CLOUD SQL AUTOMATED MAINTENANCE WINDOW TEMPLATE
# ==============================================================================

# Example snippet demonstrating the required Cloud SQL maintenance window block:
#
# resource "google_sql_database_instance" "example" {
#   name             = "appraiso-sql-instance"
#   database_version = "SQLSERVER_2019_STANDARD"
#   region           = "us-central1"
#
#   settings {
#     tier = "db-custom-2-7680"
#
#     # CIS 7.1/7.3 Maintenance Window
#     maintenance_window {
#       day          = 7        # Sunday
#       hour         = 2        # 02:00 AM UTC (Off-peak maintenance window)
#       update_track = "stable" # Receive thoroughly tested, stable security updates
#     }
#
#     ip_configuration {
#       ipv4_enabled    = false
#       private_network = var.vpc_network_id
#       ssl_mode        = "ENCRYPTED_ONLY"
#     }
#   }
# }
