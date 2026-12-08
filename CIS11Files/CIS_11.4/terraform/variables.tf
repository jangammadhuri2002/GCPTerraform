variable "project_id" {
  type        = string
  description = "Target Appraiso GCP Project ID (e.g. newaiproject-510015, smart-audit-engine-npd, smart-audit-engine-prd)."
}

variable "region" {
  type        = string
  description = "Primary GCP region."
  default     = "us-central1"
}

variable "vault_location" {
  type        = string
  description = "Multi-region or dual-region location for the isolated recovery vault."
  default     = "US"
}

variable "environment" {
  type        = string
  description = "Environment identifier (dev, npd, qa, prod)."
  default     = "dev"
}

variable "vault_retention_days" {
  type        = number
  description = "Retention period in days for objects stored in the isolated recovery vault."
  default     = 90
}

variable "lock_vault_retention" {
  type        = bool
  description = "Set true to permanently activate Google Cloud Storage Bucket Lock (WORM). Warning: irreversible."
  default     = false
}

variable "security_dr_lead_members" {
  type        = list(string)
  description = "List of user/group emails for authorized Disaster Recovery and Cloud Security Leads."
  default     = []
}
