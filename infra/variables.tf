variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "appraiso-26-dev"
}

variable "env" {
  description = "Environment name (dev, uat, prod)"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Primary GCP region"
  type        = string
  default     = "europe-west4"
}

variable "zone" {
  description = "GCP zone for Qdrant VM"
  type        = string
  default     = "europe-west4-a"
}

variable "x_octet" {
  description = "Third octet for VPC CIDR (172.23.X.0/24)"
  type        = number
  default     = 10
}

variable "worker_image" {
  description = "Container image for appraiso-ai-worker"
  type        = string
  default     = "europe-west4-docker.pkg.dev/appraiso-26-dev/appraiso/worker:latest"
}

variable "qdrant_api_key" {
  description = "API key for Qdrant Vector DB"
  type        = string
  sensitive   = true
  default     = "change-me-in-tfvars"
}
