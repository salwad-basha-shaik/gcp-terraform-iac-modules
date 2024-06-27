provider "google" {
  # Ensure you have the appropriate credentials and configuration set
  project = var.project_id
  region  = "global"
}

resource "google_billing_budget" "budget" {
  display_name = var.budget_display_name
  amount       = var.budget_amount
  calendar_period_end_date {
    month = 12
    year  = 2024
  }
  threshold_rules {
    threshold_percent = var.alert_threshold_percent
    spend_basis       = "CURRENT_SPEND"
  }
  all_updates_rule {
    pubsub_topic {
      topic = "projects/${var.project_id}/topics/budget-notifications"
    }
  }
  budget_filter {
    credit_types = var.filter_credit_types
  }
}

resource "google_pubsub_topic" "budget_notifications_topic" {
  name = "budget-notifications"
}

resource "google_pubsub_subscription" "budget_notifications_subscription" {
  name   = "budget-notifications-subscription"
  topic  = google_pubsub_topic.budget_notifications_topic.name
  ack_deadline_seconds = 10

  push_config {
    push_endpoint = "https://your-endpoint.example.com"  # Replace with your endpoint if using HTTP push notifications
  }
}

resource "google_billing_budget_alert" "budget_alert" {
  budget_id   = google_billing_budget.budget.id
  alert_emails = var.notification_emails
}

