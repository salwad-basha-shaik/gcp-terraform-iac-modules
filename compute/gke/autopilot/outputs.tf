output "gke_cluster_name" {
  value = google_container_cluster.gke_cluster.name
}

output "gke_cluster_endpoint" {
  value = google_container_cluster.gke_cluster.endpoint
}

output "gke_cluster_ca_certificate" {
  value = google_container_cluster.gke_cluster.master_auth.0.cluster_ca_certificate
}

output "gke_nodepool_name" {
  value = google_container_node_pool.gke_nodepool.name
}



output "gke_nodepool_self_link" {
  value = google_container_node_pool.gke_nodepool.id
}
