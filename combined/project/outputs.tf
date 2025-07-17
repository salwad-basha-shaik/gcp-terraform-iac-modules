output "project_id" {
  value       = google_project.new_project.project_id
  description = "ID of the created GCP project."
}

output "project_number" {
  description = "The number of the GCP project."
  value       = google_project.new_project.number
}

output "dataform_service_account_email" {
  description = "The email address of the default Dataform service account for this project."
  value       = "service-${google_project.new_project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}

output "service_id" {
  value       = [for svc in google_project_service.example : svc.id]
  description = "IDs of all the Service instances."
}

