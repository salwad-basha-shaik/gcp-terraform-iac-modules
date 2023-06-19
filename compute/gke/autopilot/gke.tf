resource "google_container_cluster" "gke_cluster" {
  name             = var.gke_cluster_name
  location         = var.region
  enable_autopilot = true
  release_channel {
    channel = "REGULAR"
  }

  network    = var.gke_cluster_vpc_name
  subnetwork = var.gke_cluster_subnet_name

  ip_allocation_policy {
    cluster_secondary_range_name  = var.cluster_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }

  private_cluster_config {
    enable_private_endpoint = var.enable_private_endpoint
    enable_private_nodes    = var.enable_private_nodes
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
    master_global_access_config {
      enabled = false
    }
  }

  master_authorized_networks_config {
    cidr_blocks {
      cidr_block = var.master_cidr_blocks
    }
  }

  maintenance_policy {
    recurring_window {
      start_time = var.recurring_window.start_time
      end_time   = var.recurring_window.end_time
      recurrence = var.recurring_window.recurrence
    }
    dynamic "maintenance_exclusion" {
      for_each = var.cluster_maintenance_exclusions
      content {
        exclusion_name = maintenance_exclusion.value.exclusion_name
        start_time     = maintenance_exclusion.value.start_time
        end_time       = maintenance_exclusion.value.end_time
        exclusion_options {
          scope = maintenance_exclusion.value.scope
        }
      }
    }
  }

  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"

  resource_labels = var.resource_labels
  # Enable Managed Service for Prometheus (MSP)
  # monitoring_config {
  #   enable_components = ["SYSTEM_COMPONENTS", "APISERVER", "CONTROLLER_MANAGER", "SCHEDULER"]
  #   managed_prometheus {
  #     enabled = true
  #   }
  # }
}
