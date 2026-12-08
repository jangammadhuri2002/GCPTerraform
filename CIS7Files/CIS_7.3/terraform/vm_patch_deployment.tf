# ==============================================================================
# CIS CONTROL 7.3: AUTOMATED OPERATING SYSTEM PATCH DEPLOYMENT TEMPLATE
# ==============================================================================

variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "newaiproject-510015"
}

variable "environment" {
  description = "Environment name (dev, uat, prod)"
  type        = string
  default     = "dev"
}

resource "google_os_config_patch_deployment" "appraiso_weekly_os_patch" {
  patch_deployment_id = "appraiso-weekly-os-patch-${var.environment}"
  project             = var.project_id
  description         = "CIS 7.3: Automated weekly OS security patching. Runs Sundays at 03:00 UTC. Excludes Qdrant via patch_group=gated_manual."

  recurring_schedule {
    time_zone {
      id = "UTC"
    }

    time_of_day {
      hours   = 3
      minutes = 0
      seconds = 0
      nanos   = 0
    }

    weekly {
      day_of_week = "SUNDAY"
    }
  }

  instance_filter {
    group_labels {
      labels = {
        patch_group = "automated_patch"
      }
    }

    exclusion_labels {
      labels = {
        patch_group = "gated_manual"
      }
    }
  }

  patch_config {
    reboot_config = "DEFAULT"

    apt {
      type = "DIST"
    }

    yum {
      security = true
    }
  }

  rollout {
    mode = "ZONE_BY_ZONE"
    disruption_budget {
      fixed = 1
    }
  }
}
