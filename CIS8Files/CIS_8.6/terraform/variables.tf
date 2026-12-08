variable "project_id" {
  type        = string
  description = "The target Google Cloud project ID (e.g. newaiproject-510015, smart-audit-engine-prd)."
  default     = "newaiproject-510015"
}

variable "vpc_network_name" {
  type        = string
  description = "The VPC network to attach the DNS query logging policy to (e.g. default, appraiso-dev-vpc)."
  default     = "default"
}

variable "dns_policy_name" {
  type        = string
  description = "Name of the Cloud DNS policy."
  default     = "appraiso-dns-logging-policy"
}

variable "siem_project_id" {
  type        = string
  description = "The central project hosting the SIEM Pub/Sub topic."
  default     = "newaiproject-510015"
}

variable "siem_topic_name" {
  type        = string
  description = "The name of the central Pub/Sub topic for DNS telemetry ingestion."
  default     = "appraiso-siem-dns-queries"
}
