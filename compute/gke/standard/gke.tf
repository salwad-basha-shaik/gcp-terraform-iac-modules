resource "google_container_cluster" "gke_cluster" {
  name               = var.gke_cluster_name
  location           = var.region
  initial_node_count = var.gke_cluster_initial_node_count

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
      enabled = true
    }
  }

  master_authorized_networks_config {
    cidr_blocks {
      cidr_block = var.master_cidr_blocks
    }
  }
  enable_legacy_abac = false
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  logging_service          = "logging.googleapis.com/kubernetes"
  monitoring_service       = "monitoring.googleapis.com/kubernetes"
  remove_default_node_pool = true
  resource_labels = var.resource_labels
}

resource "google_container_node_pool" "gke_nodepool" {
  name               = var.gke_cluster_node_pool_name
  location           = var.region
  cluster            = google_container_cluster.gke_cluster.name
  initial_node_count = var.gke_cluster_initial_node_count

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    machine_type = var.gke_cluster_machine_type
    disk_size_gb = var.gke_cluster_disk_size_gb
    metadata = {
      disable-legacy-endpoints = "true"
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
