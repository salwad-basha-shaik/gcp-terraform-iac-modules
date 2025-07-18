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


output "notification_channel" {
  description = "All attributes of the created `google_monitoring_notification_channel` resource."
  value       = try(google_monitoring_notification_channel.notification_channel[0], {})
  sensitive   = true  # Marking this output as sensitive
}

output "notification_channel_id" {
  description = "The ID of the created notification channel."
  value       = google_monitoring_notification_channel.notification_channel[0].id
}

output "module_enabled" {
  description = "Whether the module is enabled."
  value       = var.module_enabled
}

output alert_ids {
  description = "The id of the alerts"
  value       = {
    for k, v in google_monitoring_alert_policy.alert_policy :
    k => v.id
  }
}
