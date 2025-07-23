output "project_id" {
  description = "The unique ID of the created GCP project."
  value       = google_project.new_project.project_id
  sensitive   = false
}

output "project_number" {
  description = "The numeric identifier of the created GCP project."
  value       = google_project.new_project.number
  sensitive   = false
}
