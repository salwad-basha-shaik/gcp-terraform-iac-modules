# Define data sources to fetch billing account and project information
data "google_billing_account" "account" {
  billing_account = var.billing_account_id
}

data "google_project" "project" {
  project_id = var.project_id
}

# Define resources to create a billing budget and notification channel
resource "google_billing_budget" "budget" {
  billing_account = data.google_billing_account.account.id
  display_name    = var.budget_display_name

  budget_filter {
    projects = [data.google_project.project.project_id]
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
