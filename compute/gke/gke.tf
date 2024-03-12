###### gke autopilot ##############
resource "google_container_cluster" "gke_cluster_autopilot" {
  count              = var.gke_mode == "autopilot" ? 1 : 0
  name             = var.gke_cluster_name
  location         = var.region
  enable_autopilot = true
  release_channel {
    channel = "REGULAR"
  }
  

  network    = var.gke_cluster_vpc_name
  subnetwork = var.gke_cluster_subnet_name
  deletion_protection = var.deletion_protection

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
    dynamic "cidr_blocks" {
      for_each = { for authorized_networks in var.master_authorized_networks : authorized_networks.display_name => authorized_networks }
      content {
        cidr_block   = master_authorized_networks_config.value.cidr_block
        display_name = master_authorized_networks_config.value.display_name
      }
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
  resource_labels = merge(local.mandatory_resource_labels, var.labels)
}

###### gke standard ##############
resource "google_container_cluster" "gke_cluster_standard" {
  count              = var.gke_mode == "standard" ? 1 : 0
  name               = var.gke_cluster_name
  location           = var.region
  initial_node_count = "1"
  deletion_protection = var.deletion_protection

  release_channel {
    channel = "REGULAR"
  }
  resource_labels = merge(local.mandatory_resource_labels, var.labels)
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
      enabled = true
    }
  }

  master_authorized_networks_config {
    dynamic "cidr_blocks" {
      for_each = { for authorized_networks in var.master_authorized_networks : authorized_networks.display_name => authorized_networks }
      content {
        cidr_block   = master_authorized_networks_config.value.cidr_block
        display_name = master_authorized_networks_config.value.display_name
      }
    }
  }
  

  enable_legacy_abac = false
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  logging_service          = "logging.googleapis.com/kubernetes"
  monitoring_service       = "monitoring.googleapis.com/kubernetes"
  remove_default_node_pool = true
}

resource "google_container_node_pool" "gke_nodepool_standard" {
  for_each = { for gke_node in var.gke_node_pool : gke_node.gke_cluster_node_pool_name => gke_node if var.gke_mode == "standard" }
  name               = each.value.gke_cluster_node_pool_name
  location           = var.region
  cluster            = google_container_cluster.gke_cluster_standard[0].name

  autoscaling {
    min_node_count = each.value.min_node_count
    max_node_count = each.value.max_node_count
  }

  node_config {
    machine_type = each.value.gke_cluster_machine_type
    disk_size_gb = each.value.gke_cluster_disk_size_gb
    metadata = {
      disable-legacy-endpoints = "true"
    }
    taint {
      effect = "PREFER_NO_SCHEDULE"
      key    = "all-pools-example"
      value  = true
    }


    service_account = var.gke_cluster_service_account
    shielded_instance_config {
      enable_secure_boot = true
    }

  }

  upgrade_settings {
    max_surge       = "1"
    max_unavailable = "0"
  }
}