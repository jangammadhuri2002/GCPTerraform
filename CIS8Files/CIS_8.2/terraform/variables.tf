variable "appraiso_project_id" {
  type        = string
  description = "The Appraiso environment project ID (e.g. newaiproject-510015, smart-audit-engine-npd, smart-audit-engine-prd)."
}

variable "central_logging_project_id" {
  type        = string
  description = "The dedicated MSXI centralized security logging project ID hosting the Pub/Sub topic."
  default     = "" # Set by MSXI or set equal to appraiso_project_id for single-project test
}

variable "pubsub_topic_name" {
  type        = string
  description = "The Pub/Sub topic name for LevelBlue log streaming."
  default     = "appraiso-levelblue-logs-topic"
}

variable "pubsub_subscription_name" {
  type        = string
  description = "The Pub/Sub pull subscription name for the LevelBlue sensor."
  default     = "appraiso-levelblue-pull-sub"
}

variable "sink_name" {
  type        = string
  description = "The name of the Cloud Logging export sink."
  default     = "appraiso-levelblue-aggregated-sink"
}
