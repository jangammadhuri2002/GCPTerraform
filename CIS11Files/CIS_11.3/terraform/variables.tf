variable "project_id" {
  type        = string
  description = "Target Appraiso GCP Project ID (e.g. newaiproject-510015, smart-audit-engine-npd, smart-audit-engine-prd)."
}

variable "region" {
  type        = string
  description = "Primary GCP region."
  default     = "us-central1"
}

variable "backup_location" {
  type        = string
  description = "Location for the protected backup recovery vault."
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

variable "backup_retention_days" {
  type        = number
  description = "Retention period in days for the recovery vault."
  default     = 90
}

variable "lock_recovery_retention" {
  type        = bool
  description = "Set true only when ready to lock bucket retention."
  default     = false
}
