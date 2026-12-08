variable "workload_project_ids" {
  type        = list(string)
  description = "List of Appraiso workload project IDs (DEV, UAT, PROD)."
  default     = ["newaiproject-510015", "smart-audit-engine-npd", "smart-audit-engine-prd"]
}

variable "siem_project_id" {
  type        = string
  description = "Google Cloud Project ID hosting the central SIEM / LevelBlue Pub/Sub topic."
  default     = "smart-audit-engine-prd"
}

variable "siem_topic_name" {
  type        = string
  description = "Name of the Pub/Sub topic where LevelBlue Sensor pulls logs."
  default     = "appraiso-siem-audit-logs"
}

variable "sink_name" {
  type        = string
  description = "Name of the Log Router Sink in each workload project."
  default     = "appraiso-detailed-audit-to-siem-sink"
}
