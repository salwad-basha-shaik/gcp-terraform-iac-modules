output "instance_name" {
  description = "The name of the compute instance."
  value       = google_compute_instance.vm.name
}

output "instance_self_link" {
  description = "The self-link of the compute instance."
  value       = google_compute_instance.vm.self_link
}

output "instance_internal_ip" {
  description = "The internal IP address of the compute instance."
  value       = try(google_compute_instance.vm.network_interface[0].network_ip, null)
}

output "instance_external_ip" {
  description = "The external IP address of the compute instance, if applicable."
  value       = try(google_compute_instance.vm.network_interface[0].access_config[0].nat_ip, null)
}

output "instance_id" {
  description = "The unique ID of the compute instance."
  value       = google_compute_instance.vm.instance_id
}

output "instance_labels" {
  description = "The labels applied to the compute instance."
  value       = google_compute_instance.vm.labels
}