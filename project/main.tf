# modules/project/main.tf

# --------------------------------------------------------------
# Google Cloud Project Creation
# --------------------------------------------------------------
resource "google_project" "new_project" {
  name            = var.project_name
  project_id      = var.project_id
  org_id          = var.use_organization ? var.org_id : null
  folder_id       = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account = var.billing_account
  labels = merge(var.labels, {
    environment     = var.environment
  })
}

# --------------------------------------------------------------
# Define ALL local variables in a single locals block
# --------------------------------------------------------------
locals {
  project_id = google_project.new_project.project_id

  # Dynamically determine the list of notification channel IDs from the created resources
  all_email_notification_channel_ids = [
    for k, v in google_monitoring_notification_channel.email_notification_channels : v.id
  ]
}

# --------------------------------------------------------------
# Enable Google Cloud APIs for the Project
# --------------------------------------------------------------
resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services)
  project  = local.project_id
  service  = each.key
  disable_on_destroy = false
}

# --------------------------------------------------------------
# Google Cloud Monitoring Notification Channels
# --------------------------------------------------------------
resource "google_monitoring_notification_channel" "email_notification_channels" {
  for_each = toset(var.email_notification_recipient)

  project      = local.project_id
  display_name = "${var.email_notification_display_name} - ${each.key}"
  type         = "email"
  labels = {
    "email_address" = each.key
  }

  enabled = true

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}
