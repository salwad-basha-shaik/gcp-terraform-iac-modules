locals {
  is_autopilot = var.gke_mode == "autopilot"
}

# Autopilot
resource "google_container_cluster" "gke_autopilot" {
  count = local.is_autopilot ? 1 : 0

  name     = var.cluster_name
  location = var.region
  project  = var.project_id

  network    = var.network
  subnetwork = var.subnetwork

  enable_autopilot = true

  private_cluster_config {
    enable_private_nodes    = var.enable_private_nodes
    enable_private_endpoint = var.enable_private_endpoint
  }

  release_channel {
    channel = "REGULAR"
  }

  ip_allocation_policy {}
}

# Standard
resource "google_container_cluster" "gke_standard" {
  count = local.is_autopilot ? 0 : 1

  name               = var.cluster_name
  location           = var.location
  project            = var.project_id
  initial_node_count = var.initial_node_count

  network    = var.network
  subnetwork = var.subnetwork

  remove_default_node_pool = true

  private_cluster_config {
    enable_private_nodes    = var.enable_private_nodes
    enable_private_endpoint = var.enable_private_endpoint
  }

  ip_allocation_policy {}

  release_channel {
    channel = "REGULAR"
  }
}

# Node Pool for Standard Mode
resource "google_container_node_pool" "standard_nodes" {
  count   = local.is_autopilot ? 0 : 1
  name    = "${var.cluster_name}-pool"
  cluster = google_container_cluster.gke_standard[0].name
  location = var.location

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    machine_type = var.machine_type
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}
