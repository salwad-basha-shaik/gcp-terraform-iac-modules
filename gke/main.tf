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
# Service Account (Optional)
# --------------------------------------------------------------
resource "google_service_account" "cluster_service_account" {
  count        = var.create_service_account ? 1 : 0
  account_id   = "${var.cluster_name}-sa"
  display_name = "GKE Cluster Service Account for ${var.cluster_name}"
  description  = "Service account for GKE cluster ${var.cluster_name}"
  project      = var.project_id
}

resource "google_project_iam_member" "cluster_service_account_roles" {
  for_each = var.create_service_account ? toset(var.service_account_roles) : []
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.cluster_service_account[0].email}"

  depends_on = [google_service_account.cluster_service_account]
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

  # Service Mesh (Istio) - Optional
  dynamic "service_external_ips_config" {
    for_each = var.enable_service_mesh ? [1] : []
    content {
      enabled = true
    }
  }

  # Gateway API Config (Required for Service Mesh)
  dynamic "gateway_api_config" {
    for_each = var.enable_service_mesh ? [1] : []
    content {
      channel = "CHANNEL_STANDARD"
    }
  }

  # Custom Service Account (Optional)
  dynamic "node_config" {
    for_each = (var.create_service_account || var.service_account_email != null) ? [1] : []
    content {
      service_account = var.create_service_account ? google_service_account.cluster_service_account[0].email : var.service_account_email
      oauth_scopes = [
        "https://www.googleapis.com/auth/devstorage.read_only",
        "https://www.googleapis.com/auth/logging.write",
        "https://www.googleapis.com/auth/monitoring",
      ]
    }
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

  # Secret Manager CSI Driver (Optional)
  dynamic "addons_config" {
    for_each = var.enable_secret_manager ? [1] : []
    content {
      gcs_fuse_csi_driver_config {
        enabled = false
      }
      gce_persistent_disk_csi_driver_config {
        enabled = true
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

  # Maintenance window configuration
  dynamic "maintenance_policy" {
    for_each = var.enable_maintenance_window ? [1] : []
    content {
      recurring_window {
        start_time = var.maintenance_window_start_time
        end_time   = var.maintenance_window_end_time
        recurrence = var.maintenance_window_recurrence
      }
    }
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
