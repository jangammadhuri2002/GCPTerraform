# ==============================================================================
# CIS CONTROL 7.3: AUTOMATED OPERATING SYSTEM PATCH MANAGEMENT (GCP VM MANAGER)
# Automated Weekly Sunday 03:00 AM UTC OS Patch Deployment with Qdrant Exclusion
# ==============================================================================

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

  # ===========================================================================
  # SMART INSTANCE TARGETING & QDRANT EXCLUSION FENCE
  # ===========================================================================
  instance_filter {
    # 1. Target general Appraiso VMs:
    group_labels {
      labels = {
        patch_group = "automated_patch"
      }
    }

    # 2. Smart Exclusion Fence: Strictly exclude Qdrant Vector DB VM
    exclusion_labels {
      labels = {
        patch_group = "gated_manual"
      }
    }
  }

  # ===========================================================================
  # PATCH CONFIGURATION (SECURITY UPDATES ONLY)
  # ===========================================================================
  patch_config {
    reboot_config = "DEFAULT" # Reboots only if kernel update requires it

    apt {
      type = "DIST" # Upgrades security packages on Debian/Ubuntu
    }

    yum {
      security = true # Security updates only on RHEL/CentOS
    }
  }

  # Rollout configuration: update 1 zone at a time to prevent fleet outages
  rollout {
    mode = "ZONE_BY_ZONE"
    disruption_budget {
      fixed = 1
    }
  }
}
