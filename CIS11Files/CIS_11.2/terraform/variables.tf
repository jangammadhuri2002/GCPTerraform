variable "project_id" {
  type        = string
  description = "Target Appraiso GCP Project ID (e.g. newaiproject-510015, smart-audit-engine-npd, smart-audit-engine-prd)."
}

variable "region" {
  type        = string
  description = "Primary GCP region."
  default     = "us-central1"
}

variable "zone" {
  type        = string
  description = "Primary GCP zone for Compute Engine disks (e.g., Qdrant VM)."
  default     = "us-central1-a"
}

variable "environment" {
  type        = string
  description = "Environment identifier (dev, npd, qa, prod)."
  default     = "dev"
}

variable "enable_sql_instance" {
  type        = bool
  description = "Set true when provisioning Cloud SQL via this template."
  default     = false
}

variable "sql_tier" {
  type        = string
  description = "Cloud SQL machine tier."
  default     = "db-custom-2-7680"
}

variable "vpc_network_id" {
  type        = string
  description = "Private VPC network self-link for Cloud SQL private IP."
  default     = ""
}

variable "sql_backup_start_time" {
  type        = string
  description = "Daily automated backup start time in UTC (HH:MM)."
  default     = "02:00"
}

variable "sql_retained_backups" {
  type        = number
  description = "Number of automated daily backups to retain rolling forward."
  default     = 30
}

variable "enable_qdrant_vm" {
  type        = bool
  description = "Set true when provisioning the Qdrant persistent disk and snapshot attachment."
  default     = false
}

variable "qdrant_disk_size_gb" {
  type        = number
  description = "Size in GB for Qdrant Vector DB persistent SSD."
  default     = 100
}

variable "snapshot_retention_days" {
  type        = number
  description = "Number of days to retain GCE persistent disk snapshots."
  default     = 30
}

variable "alert_notification_channel_id" {
  type        = string
  description = "Optional Cloud Monitoring notification channel ID for backup failure alerts."
  default     = ""
}
