output "cluster_name" {
  value = var.cluster_name
}

output "endpoint" {
  value = local.is_autopilot ? google_container_cluster.gke_autopilot[0].endpoint : google_container_cluster.gke_standard[0].endpoint
}

output "master_version" {
  value = local.is_autopilot ? google_container_cluster.gke_autopilot[0].master_version : google_container_cluster.gke_standard[0].master_version
}

output "node_pool_name" {
  value = local.is_autopilot ? null : google_container_node_pool.standard_nodes[0].name
}
