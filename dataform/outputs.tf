# --- Outputs ---

output "dataform_repository_id" {
  description = "The name (ID) of the Dataform repository."
  value       = google_dataform_repository.dataform_github_repo.name
}

output "dataform_repository_url" {
  description = "URL to view the Dataform repository in the Google Cloud Console."
  value       = "https://console.cloud.google.com/dataform/repositories/${google_dataform_repository.dataform_github_repo.name}?project=${var.project_id}"
}

output "dataform_release_config_id" {
  description = "The name (ID) of the Dataform release configuration."
  value       = google_dataform_repository_release_config.dataform_release_config.name
}

output "dataform_release_config_url" {
  description = "URL to view the Dataform release configuration in the Google Cloud Console."
  value       = "https://console.cloud.google.com/dataform/repositories/${google_dataform_repository.dataform_github_repo.name}/releaseConfigs/${google_dataform_repository_release_config.dataform_release_config.name}/details?project=${var.project_id}"
}

output "dataform_workflow_config_id" {
  description = "The name (ID) of the Dataform workflow configuration."
  value       = google_dataform_repository_workflow_config.dataform_workflow_config.name
}

output "dataform_workflow_config_url" {
  description = "URL to view the Dataform workflow configuration in the Google Cloud Console."
  value       = "https://console.cloud.google.com/dataform/repositories/${google_dataform_repository.dataform_github_repo.name}/workflowConfigs/${google_dataform_repository_workflow_config.dataform_workflow_config.name}/details?project=${var.project_id}"
}

output "dataform_service_account_email" {
  description = "The Dataform service account email that will run Dataform jobs."
  value       = "service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}