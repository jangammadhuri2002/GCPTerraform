variable "workload_project_ids" {
  type        = list(string)
  description = "List of Appraiso workload project IDs to centralize logs from (e.g. DEV, UAT, PROD)."
  default     = ["newaiproject-510015", "smart-audit-engine-npd", "smart-audit-engine-prd"]
}

variable "central_destination_uri" {
  type        = string
  description = "The central destination URI (e.g. pubsub.googleapis.com/projects/msxi-secops/topics/appraiso-siem-logs or bigquery.googleapis.com/...)."
  default     = "pubsub.googleapis.com/projects/smart-audit-engine-prd/topics/appraiso-central-siem-logs"
}

variable "sink_name" {
  type        = string
  description = "Name of the centralized log sink."
  default     = "appraiso-central-security-audit-sink"
}

variable "is_pubsub_destination" {
  type        = bool
  description = "True if destination is a Cloud Pub/Sub topic."
  default     = true
}

variable "central_project_id" {
  type        = string
  description = "The central security project hosting the destination topic or bucket."
  default     = "smart-audit-engine-prd"
}

variable "pubsub_topic_name" {
  type        = string
  description = "Name of the Pub/Sub topic if destination is Pub/Sub."
  default     = "appraiso-central-siem-logs"
}
