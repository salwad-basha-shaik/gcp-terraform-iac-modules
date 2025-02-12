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
