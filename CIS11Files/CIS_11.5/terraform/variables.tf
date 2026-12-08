variable "project_id" {
  type        = string
  description = "Target Appraiso GCP Project ID (e.g. newaiproject-510015, smart-audit-engine-npd, smart-audit-engine-prd)."
}

variable "region" {
  type        = string
  description = "Primary GCP region."
  default     = "us-central1"
}

variable "environment" {
  type        = string
  description = "Environment identifier (dev, npd, qa, prod)."
  default     = "dev"
}

variable "enable_test_restore_bucket" {
  type        = bool
  description = "Set true when creating a temporary isolated testing bucket for restore drills."
  default     = false
}
