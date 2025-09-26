# --------------------------------------------------------------
# Cluster Information Outputs
# --------------------------------------------------------------

output "cluster_name" {
  description = "The name of the GKE Autopilot cluster."
  value       = google_container_cluster.autopilot_cluster.name
}

output "cluster_endpoint" {
  description = "The IP address of the cluster master."
  value       = google_container_cluster.autopilot_cluster.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "The public certificate that is the root of trust for the cluster."
  value       = google_container_cluster.autopilot_cluster.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "cluster_location" {
  description = "The location of the cluster."
  value       = google_container_cluster.autopilot_cluster.location
}

output "workload_identity_pool" {
  description = "The Workload Identity pool for the cluster."
  value       = google_container_cluster.autopilot_cluster.workload_identity_config[0].workload_pool
}

# --------------------------------------------------------------
# Service Account Outputs
# --------------------------------------------------------------

output "service_account_email" {
  description = "The email address of the service account used by the cluster (existing service account only)."
  value       = var.service_account_email
}
