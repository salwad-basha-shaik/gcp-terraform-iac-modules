# main.tf (Your current, consolidated Terraform configuration for the project)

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
    project_id      = var.project_id
    environment     = var.environment
    platform        = var.platform
    created_by      = "iac_tool_ran_by_ccoe_team"
  })
}

# --------------------------------------------------------------
# Define ALL local variables in a single locals block
# --------------------------------------------------------------
locals {
  project_id = google_project.new_project.project_id

  # Dynamically determine the list of notification channel IDs from the created resources
  # Using a 'for' loop for more robustness when extracting IDs from for_each resources
  all_email_notification_channel_ids = [
    for k, v in google_monitoring_notification_channel.email_notification_channels : v.id
  ]

  # Transform the raw alert policies from variables into a format
  transformed_monitoring_alert_policies = {
    for policy_key, policy_value in var.monitoring_alert_policies : policy_key => {
      display_name = policy_value.display_name
      combiner     = policy_value.combiner
      conditions   = policy_value.conditions
      documentation = policy_value.documentation
      enabled       = policy_value.enabled
      
      # Here, replace the placeholder with the list of actual channel IDs
      notification_channels = flatten([
        for channel_ref_template in try(policy_value.notification_channels, []) :
        channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
      ])
    }
  }
}

# --------------------------------------------------------------
# IAM Role Bindings for the Project
# --------------------------------------------------------------
resource "google_project_iam_binding" "project_binding" {
  project  = local.project_id
  for_each = var.role_bindings

  role     = each.value.role_name
  members  = each.value.members
}

# --------------------------------------------------------------
# Enable Google Cloud APIs for the Project
# --------------------------------------------------------------
resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services)
  project = local.project_id
  service = each.key
  disable_on_destroy = false
}

# --------------------------------------------------------------
# Google Cloud Monitoring Notification Channels (BACK TO MULTIPLE CHANNELS)
# --------------------------------------------------------------
resource "google_monitoring_notification_channel" "email_notification_channels" { # RESOURCE NAME IS BACK TO PLURAL
  for_each = toset(var.email_notification_recipient) # BACK TO USING for_each

  project      = local.project_id
  display_name = "${var.email_notification_display_name} - ${each.key}" # Appends recipient to display name
  type         = "email"
  labels = {
    "email_address" = each.key # 'each.key' is the individual email address
  }

  enabled     = true

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}

# --------------------------------------------------------------
# Google Cloud Monitoring Alert Policies
# --------------------------------------------------------------
resource "google_monitoring_alert_policy" "project_alert_policies" {
  for_each = local.transformed_monitoring_alert_policies

  project      = local.project_id
  display_name = each.value.display_name
  combiner     = each.value.combiner

  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name

      condition_threshold {
        filter          = replace(conditions.value.filter_template, "{{PROJECT_ID}}", local.project_id)
        duration        = conditions.value.duration
        comparison      = conditions.value.comparison
        threshold_value = conditions.value.threshold

        dynamic "aggregations" {
          for_each = lookup(conditions.value, "aggregations", [])
          content {
            alignment_period   = aggregations.value.alignment_period
            per_series_aligner = aggregations.value.per_series_aligner
            group_by_fields    = lookup(aggregations.value, "group_by_fields", null)
          }
        }

        dynamic "trigger" {
          for_each = lookup(conditions.value, "trigger", [])
          content {
            count   = lookup(trigger.value, "count", null)
            percent = lookup(trigger.value, "percent", null)
          }
        }
      }
    }
  }

  notification_channels = each.value.notification_channels

  dynamic "documentation" {
    for_each = try(each.value.documentation, [])
    content {
      content   = documentation.value.content
      mime_type = lookup(documentation.value, "mime_type", "text/markdown")
    }
  }

  enabled = try(each.value.enabled, true)
}