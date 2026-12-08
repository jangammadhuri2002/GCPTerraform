# ==============================================================================
# CIS CONTROL 7.2: GCP SCC MUTE RULE FOR OPERATIONAL EXCEPTION (QDRANT HOLD)
# ==============================================================================
# Documents formal risk acceptance in GCP Security Command Center.
# Findings matching the Qdrant VM are muted from false-alarm alerts
# while remaining cataloged in the auditor exception inventory.

variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "newaiproject-510015"
}

resource "google_scc_project_mute_config" "qdrant_operational_hold" {
  mute_config_id = "qdrant-stateful-hold"
  parent         = "projects/${var.project_id}"
  type           = "STATIC"
  description    = "CIS 7.2 Operational Exception EXC-CIS7-QDRANT-01: Stateful vector DB VM excluded from automated disruptive patching and active port fuzzing. Compensating controls: Private VPC, no public IP, snapshot-first off-peak patching."

  filter = "resource.name:\"qdrant\" OR resource.display_name:\"qdrant\""
}
