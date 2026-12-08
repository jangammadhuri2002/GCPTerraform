variable "project_id" {
  description = "The target GCP project ID"
  type        = string
  default     = "smart-audit-engine-prd"
}

variable "region" {
  description = "Default GCP compute region"
  type        = string
  default     = "us-central1"
}

variable "storage_location" {
  description = "Location type for the Cloud Storage retention bucket (US multi-region or specific region)"
  type        = string
  default     = "US"
}

variable "environment" {
  description = "Environment identifier (dev, npd, prd)"
  type        = string
  default     = "prd"
}

variable "lock_retention_policy" {
  description = "Set to true in production to permanently lock the 400-day bucket retention policy (IRREVERSIBLE)"
  type        = bool
  default     = false
}
