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
  location = var.region
  project  = var.project_id

  # Enable Autopilot
  enable_autopilot = true

  # Network configuration
  network    = var.network
  subnetwork = var.subnetwork

  # Secret Manager Config
  dynamic "secret_manager_config" {
    for_each = var.enable_secret_manager ? [1] : []
    content {
      enabled = true
    }
  }
  # IP allocation policy
  ip_allocation_policy {
    cluster_secondary_range_name  = var.cluster_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }

  # Private cluster configuration
  private_cluster_config {
    enable_private_nodes    = var.enable_private_nodes
    enable_private_endpoint = var.enable_private_endpoint
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block

    dynamic "master_global_access_config" {
      for_each = var.enable_master_global_access != null ? [1] : []
      content {
        enabled = var.enable_master_global_access
      }
    }
  }

  # Master authorized networks (authorizedNetworksConfig)
  dynamic "master_authorized_networks_config" {
    for_each = var.enable_authorized_networks ? [1] : []
    content {
      gcp_public_cidrs_access_enabled = var.gcp_public_cidrs_access_enabled

      dynamic "cidr_blocks" {
        for_each = var.authorized_networks_cidr_blocks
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

  # Network configuration (networkConfig)
  datapath_provider = var.datapath_provider

  # Gateway API Config (part of networkConfig)
  dynamic "gateway_api_config" {
    for_each = var.enable_gateway_api ? [1] : []
    content {
      channel = var.gateway_api_channel
    }
  }

  # Network policy
  dynamic "network_policy" {
    for_each = var.enable_network_policy ? [1] : []
    content {
      enabled = var.enable_network_policy
    }
  }

  # Monitoring configuration
  monitoring_config {
    enable_components = var.monitoring_components

    dynamic "managed_prometheus" {
      for_each = var.enable_managed_prometheus ? [1] : []
      content {
        enabled = var.enable_managed_prometheus
      }
    }

    dynamic "advanced_datapath_observability_config" {
      for_each = var.enable_advanced_datapath_observability ? [1] : []
      content {
        enable_metrics = var.advanced_datapath_observability_enable_metrics
        enable_relay   = var.advanced_datapath_observability_enable_relay
      }
    }
  }

  # Logging configuration
  logging_config {
    enable_components = var.logging_components
  }

  # Binary authorization
  binary_authorization {
    evaluation_mode = var.binary_authorization_mode
  }

  # Security Configurations

  # Google Groups for RBAC (Optional)
  dynamic "authenticator_groups_config" {
    for_each = var.enable_google_groups_rbac ? [1] : []
    content {
      security_group = var.google_groups_security_group
    }
  }

  # Database Encryption (Application-layer encryption)
  dynamic "database_encryption" {
    for_each = var.enable_database_encryption ? [1] : []
    content {
      state    = "ENCRYPTED"
      key_name = var.database_encryption_key
    }
  }

  # Workload Identity Config (enables Secret Manager access)
  dynamic "workload_identity_config" {
    for_each = var.enable_secret_manager ? [1] : []
    content {
      workload_pool = "${var.project_id}.svc.id.goog"
    }
  }

  # Service Account configuration for Autopilot cluster
  dynamic "cluster_autoscaling" {
    for_each = var.service_account_email != null ? [1] : []
    content {
      auto_provisioning_defaults {
        service_account = var.service_account_email
      }
    }
  }

  # Security Posture (Optional)
  dynamic "security_posture_config" {
    for_each = var.enable_security_posture ? [1] : []
    content {
      mode               = var.security_posture_mode
      vulnerability_mode = var.security_posture_vulnerability_mode
    }
  }

  # Maintenance policy
  dynamic "maintenance_policy" {
    for_each = var.enable_maintenance_policy ? [1] : []
    content {
      dynamic "recurring_window" {
        for_each = var.maintenance_recurring_window != null ? [1] : []
        content {
          start_time = var.maintenance_recurring_window.start_time
          end_time   = var.maintenance_recurring_window.end_time
          recurrence = var.maintenance_recurring_window.recurrence
        }
      }
    }
  }

  # Vertical Pod Autoscaling (Required for Autopilot - always enabled)
  vertical_pod_autoscaling {
    enabled = true
  }

  # Notification configuration
  dynamic "notification_config" {
    for_each = var.enable_notification_config ? [1] : []
    content {
      pubsub {
        enabled = var.notification_pubsub_enabled
        topic   = var.notification_pubsub_topic
      }
    }
  }

  # Resource labels
  resource_labels = merge(var.labels, var.resource_labels)

  lifecycle {
    ignore_changes = [
      node_pool,
      initial_node_count,
    ]
  }
}