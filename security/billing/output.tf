output "budget_id" {
  description = "The ID of the created billing budget."
  value       = google_billing_budget.budget.id
}

output "pubsub_topic_name" {
  description = "The name of the Pub/Sub topic created for budget notifications."
  value       = google_pubsub_topic.budget_notifications_topic.name
}

output "pubsub_subscription_name" {
  description = "The name of the Pub/Sub subscription created for budget notifications."
  value       = google_pubsub_subscription.budget_notifications_subscription.name
}

output "alert_emails" {
  description = "Email addresses configured to receive budget alert notifications."
  value       = google_billing_budget_alert.budget_alert.alert_emails
}

