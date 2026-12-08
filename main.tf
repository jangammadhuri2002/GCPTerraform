terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  vpc_name    = "msxi-${var.env}-vpc"
  subnet_name = "msxi-${var.env}-subnet"
  subnet_cidr = "172.23.10.0/24"
  qdrant_ip   = "172.23.10.10"
}
