# --------------------------------------------------------------
# Common Validations
# --------------------------------------------------------------
module "common_validation" {
  source      = "../common/"
  labels      = var.labels
  platform    = var.platform
  environment = var.environment
}

# --------------------------------------------------------------
# GKE Autopilot Cluster
# --------------------------------------------------------------
resource "google_container_cluster" "autopilot_cluster" {
  name     = var.cluster_name
  location = var.location
  project  = var.project_id

  # Enable Autopilot
  enable_autopilot = true

  # Network configuration
  network    = var.network
  subnetwork = var.subnetwork

  # IP allocation policy
  ip_allocation_policy {
    cluster_secondary_range_name  = var.cluster_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }

  # Private cluster configuration
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = var.enable_private_endpoint
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
  }

  # Master authorized networks
  dynamic "master_authorized_networks_config" {
    for_each = var.enable_master_authorized_networks ? [1] : []
    content {
      dynamic "cidr_blocks" {
        for_each = var.master_authorized_networks
        content {
          cidr_block   = cidr_blocks.value.cidr_block
          display_name = cidr_blocks.value.display_name
        }
      }
    }
  }

  # Release channel
  release_channel {
    channel = var.release_channel
  }

  # Monitoring configuration with Cloud Trace
  monitoring_config {
    enable_components = [
      "SYSTEM_COMPONENTS",
      "WORKLOADS"
    ]
    managed_prometheus {
      enabled = var.enable_managed_prometheus
    }
    advanced_datapath_observability_config {
      enable_metrics = true
      enable_relay   = true
    }
  }

  # Logging configuration for Cloud Trace
  logging_config {
    enable_components = [
      "SYSTEM_COMPONENTS", 
      "WORKLOADS"
    ]
  }

  # Dataplane V2 observability
  datapath_provider = "ADVANCED_DATAPATH"

  # Binary authorization
  binary_authorization {
    evaluation_mode = var.binary_authorization_mode
  }

  # Labels
  resource_labels = var.labels

  lifecycle {
    ignore_changes = [
      node_config,
      node_pool,
      initial_node_count,
    ]
  }
}
