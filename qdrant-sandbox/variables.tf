variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "env" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
}

variable "zone" {
  description = "GCP Zone"
  type        = string
}

variable "qdrant_api_key" {
  description = "API key for Qdrant Vector DB"
  type        = string
  sensitive   = true
  default     = "testing-qdrant-api-key-change-me"
}
