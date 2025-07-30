# --- Outputs ---
output "dataform_repository_url" {
  description = "URL of the Dataform repository in Google Cloud Console"
  value       = "https://console.cloud.google.com/dataform/repositories/${google_dataform_repository.dataform_github_repo.name}?project=${var.project_id}"
}

output "dataform_release_config_url" {
  description = "URL of the Dataform Release Configuration"
  value       = "https://console.cloud.google.com/dataform/repositories/${google_dataform_repository.dataform_github_repo.name}/releaseConfigs/${google_dataform_repository_release_config.dataform_release_config.name}/details?project=${var.project_id}"
}

output "dataform_workflow_config_url" {
  description = "URL of the Dataform Workflow Configuration"
  value       = "https://console.cloud.google.com/dataform/repositories/${google_dataform_repository.dataform_github_repo.name}/workflowConfigs/${google_dataform_repository_workflow_config.dataform_workflow_config.name}/details?project=${var.project_id}"
}

output "dataform_service_account" {
  description = "The Dataform service account that will run jobs"
  value       = "service-${data.google_project.project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}