output "budget_id" {
  description = "The ID of the created billing budget."
  value       = google_billing_budget.budget.id
}

output "notification_channel_id" {
  description = "The ID of the created notification channel."
  value       = google_monitoring_notification_channel.notification_channel.id
}
