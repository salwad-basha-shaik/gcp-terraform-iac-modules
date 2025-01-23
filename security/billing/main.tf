# Define the monitoring notification channels for each email address
resource "google_monitoring_notification_channel" "notification_channel" {
  for_each = toset(var.notification_email_addresses)

  type          = var.notification_channel_type
  display_name  = "${each.value} - Notification Channel"
  labels = {
    email_address = each.value
  }
}

# Define the billing budget
resource "google_billing_budget" "budget" {
  billing_account = var.billing_account_id
  display_name    = var.budget_display_name

  budget_filter {
    projects = ["projects/${var.project_id}"]
  }

  amount {
    specified_amount {
      currency_code = "USD"
      units         = var.budget_amount
    }
  }

  threshold_rules {
    threshold_percent = var.alert_threshold_percent
  }

  all_updates_rule {
    monitoring_notification_channels = [
      for channel in google_monitoring_notification_channel.notification_channel : channel.name
    ]
    disable_default_iam_recipients = true
  }
}
