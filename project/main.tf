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
    environment = var.environment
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

  # Transform the raw alert policies from variables into a format
  # suitable for the child monitoring_alert_policy module.
  # This local is crucial for injecting the actual notification channel IDs.
  transformed_monitoring_alert_policies_for_child = {
    for policy_key, policy_value in var.monitoring_alert_policies : policy_key => {
      display_name = policy_value.display_name
      combiner     = policy_value.combiner
      conditions   = policy_value.conditions
      documentation = policy_value.documentation
      enabled       = policy_value.enabled

      # Replace the placeholder with the list of actual channel IDs from this module's resources
      notification_channels = flatten([
        for channel_ref_template in try(policy_value.notification_channels, []) :
        channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
      ])
    }
  }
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

# --------------------------------------------------------------
# Call the Google Cloud Monitoring Alert Policy Module
# --------------------------------------------------------------
module "gcp_alert_policies" {
  # The source path is relative to the 'project' module's directory.
  # Assuming 'gcp_monitoring_alert_policy' is a sibling directory to 'project'
  source = "../gcp_monitoring_alert_policy"

  project_id                = local.project_id
  monitoring_alert_policies = local.transformed_monitoring_alert_policies_for_child

  # Pass labels and mandatory_labels_keys directly from this module's inputs
  labels                = var.labels
  mandatory_labels_keys = var.mandatory_labels_keys

  # Ensure the monitoring API is enabled before creating policies.
  # This is crucial for the alert policy resource to work.
  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}