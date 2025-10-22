# --------------------------------------------------------------
# Cluster Information Outputs
# --------------------------------------------------------------

output "cluster_name" {
  description = "The name of the cluster"
  value       = google_container_cluster.gke.name
}

output "endpoint" {
  description = "The endpoint of the Kubernetes cluster"
  value       = google_container_cluster.gke.endpoint
}

output "location" {
  description = "The location of the cluster"
  value       = google_container_cluster.gke.location
}

output "self_link" {
  description = "The URI of the created cluster"
  value       = google_container_cluster.gke.self_link
}

output "master_version" {
  description = "The Kubernetes master version"
  value       = google_container_cluster.gke.master_version
}

# --------------------------------------------------------------
# Service Account Outputs
# --------------------------------------------------------------

output "service_account_email" {
  description = "The email address of the service account used by the cluster (existing service account only)."
  value       = var.service_account_email
}
