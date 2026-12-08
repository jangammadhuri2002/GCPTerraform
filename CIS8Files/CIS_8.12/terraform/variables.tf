variable "project_id" {
  description = "The target Appraiso GCP project ID"
  type        = string
  default     = "smart-audit-engine-prd"
}

variable "region" {
  description = "Default GCP compute region"
  type        = string
  default     = "us-central1"
}

variable "siem_project_id" {
  description = "Central MSXI Security Logging Project ID hosting the SIEM Pub/Sub topic"
  type        = string
  default     = "smart-audit-engine-prd"
}

variable "pubsub_topic_name" {
  description = "Pub/Sub topic ingested by the LevelBlue sensor"
  type        = string
  default     = "siem-levelblue-audit-logs"
}
