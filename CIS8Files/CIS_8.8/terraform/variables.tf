variable "project_id" {
  description = "The target GCP project ID where compute workloads and command logging are hosted"
  type        = string
  default     = "smart-audit-engine-prd"
}

variable "region" {
  description = "Default GCP compute region"
  type        = string
  default     = "us-central1"
}

variable "siem_project_id" {
  description = "The central SIEM management GCP project hosting the Pub/Sub topic"
  type        = string
  default     = "smart-audit-engine-prd"
}

variable "pubsub_topic_name" {
  description = "The name of the Pub/Sub topic ingested by the MSXI LevelBlue SIEM sensor"
  type        = string
  default     = "siem-levelblue-audit-logs"
}
