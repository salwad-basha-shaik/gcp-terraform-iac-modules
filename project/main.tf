# main.tf

# --------------------------------------------------------------
# Google Cloud Project Creation
# --------------------------------------------------------------
resource "google_project" "new_project" {
  name        = var.project_name
  project_id  = var.project_id

  # Conditional attachment to Organization or Folder
  # NOTE: folder_id here expects just the numeric ID, e.g., "869193926441"
  org_id      = var.use_organization ? var.org_id : null
  folder_id   = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}" # Corrected folder_id format for folders/ID

  billing_account = var.billing_account

  # Merge provided labels with common/derived labels
  labels = merge(var.labels, {
    project_id        = var.project_id
    environment       = var.environment
    application_name  = var.application_name
    platform          = var.platform
    created_by        = "iac_tool_ran_by_ccoe_team"
  })
}

# --------------------------------------------------------------
# Define a local variable for the project ID for easier referencing
# THIS BLOCK MUST BE PLACED AFTER google_project.new_project
# AND BEFORE ANY OTHER RESOURCES THAT USE local.project_id
# --------------------------------------------------------------
locals {
  project_id = google_project.new_project.project_id
}

# --------------------------------------------------------------
# IAM Role Bindings for the Project
# --------------------------------------------------------------
resource "google_project_iam_binding" "project_binding" {
  project  = local.project_id # Reference the newly created project
  for_each = var.role_bindings # Iterate over the map of role definitions

  role     = each.value.role_name
  members  = each.value.members
}

# --------------------------------------------------------------
# Enable Google Cloud APIs for the Project
# --------------------------------------------------------------
resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services) # Iterate over the list of service names

  project = local.project_id # Reference the newly created project
  service = each.key

  # Set to false to prevent Terraform from attempting to disable the API on 'terraform destroy'
  # which can lead to issues if other resources depend on the API.
  disable_on_destroy = false
}

# --------------------------------------------------------------
# Google Cloud Monitoring Alert Policies
# --------------------------------------------------------------
resource "google_monitoring_alert_policy" "project_alert_policies" {
  for_each = var.monitoring_alert_policies # Iterate over the map of alert policy definitions

  project      = local.project_id # Reference the newly created project
  display_name = each.value.display_name
  combiner     = each.value.combiner

  # Dynamic block for conditions, allowing multiple conditions per policy
  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name

      # Condition Threshold for metric-based alerts
      condition_threshold {
        # Construct the filter string by replacing the placeholder with local.project_id
        filter     = replace(conditions.value.filter_template, "{{PROJECT_ID}}", local.project_id) # <-- Corrected filter usage
        duration   = conditions.value.duration
        comparison = conditions.value.comparison
        threshold_value = conditions.value.threshold # <-- Corrected to threshold_value

        # Optional: Aggregations for processing metric data (e.g., mean CPU over 5 min)
        dynamic "aggregations" {
          for_each = lookup(conditions.value, "aggregations", [])
          content {
            alignment_period   = aggregations.value.alignment_period
            per_series_aligner = aggregations.value.per_series_aligner
            group_by_fields    = lookup(aggregations.value, "group_by_fields", null)
          }
        }

        # Optional: Trigger for percentage-based alerts (e.g., % of healthy instances)
        dynamic "trigger" {
          for_each = lookup(conditions.value, "trigger", [])
          content {
            count   = lookup(trigger.value, "count", null)
            percent = lookup(trigger.value, "percent", null)
          }
        }
      }
      # You can add other condition types like 'condition_absent' here if needed
      # condition_absent {}
    }
  }

  # Optional: Notification Channels where alerts are sent (e.g., email, PagerDuty)
  # These require the full resource ID of existing notification channels.
  notification_channels = [
    for channel_template in try(each.value.notification_channels, []) :
    replace(channel_template, "{{EMAIL_CHANNEL_ID}}", var.email_notification_channel_id)
  ]

  dynamic "documentation" {
    for_each = try(each.value.documentation, [])
    content {
      content   = documentation.value.content
      mime_type = lookup(documentation.value, "mime_type", "text/markdown")
    }
  }

  enabled = try(each.value.enabled, true) # Policy enabled by default
}