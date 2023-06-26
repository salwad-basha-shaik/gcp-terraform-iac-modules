output "project_id" {
  value       = google_project.new_project.project_id
  description = "ID of the created GCP project."
}