resource "google_billing_budget" "budget" {
  billing_account = data.google_billing_account.account.id
  display_name    = var.budget_display_name

  budget_filter {
    projects = [project.project_id]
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
      google_monitoring_notification_channel.notification_channel.name,
    ]
    disable_default_iam_recipients = true
  }
}

resource "google_monitoring_notification_channel" "notification_channel" {
  display_name = var.notification_channel_display_name
  type         = var.notification_channel_type

  labels = {
    email_address = var.notification_email_address
  }
}
