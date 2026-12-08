variable "project_id" {
  type        = string
  description = "Target Appraiso GCP Project ID (e.g., newaiproject-510015, smart-audit-engine-npd, smart-audit-engine-prd)."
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

variable "backup_location" {
  type        = string
  description = "Dual-region or multi-region location for the GCS recovery vault."
  default     = "US"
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

variable "backup_retention_days" {
  type        = number
  description = "Minimum retention period in days for objects in the recovery vault."
  default     = 90
}

variable "lock_recovery_retention" {
  type        = bool
  description = "Set true only when ready to irreversibly lock bucket retention (CIS 11.4)."
  default     = false
}

variable "snapshot_retention_days" {
  type        = number
  description = "Number of days to retain GCE persistent disk snapshots (e.g., Qdrant VM)."
  default     = 30
}
