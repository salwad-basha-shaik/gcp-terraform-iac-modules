# main.tf

# --------------------------------------------------------------
# Google Cloud Project Creation
# --------------------------------------------------------------

resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  #folder_id  = "${var.parent_type}/${var.parent_folder_id}"
  org_id    = var.use_organization ? var.org_id : null
  folder_id = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account     = var.billing_account
  labels              = merge(var.labels, {
    project_id        = var.project_id
    environment       = var.environment
    application_name  = var.application_name
    platform          = var.platform
    created_by        = "iac_tool_ran_by_ccoe_team"
  })
}

# --------------------------------------------------------------
# IAM Role Bindings for the Project
# --------------------------------------------------------------

resource "google_project_iam_binding" "project_binding" {
  project  = google_project.new_project.project_id
 for_each = var.role_bindings
 role    = each.value.role_name
 members = each.value.members
}

# --------------------------------------------------------------
# Enable Google Cloud APIs for the Project
# --------------------------------------------------------------

resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services) # Iterate over the list of service names

  project = google_project.new_project.project_id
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

  project      = google_project.new_project.project_id
  display_name = each.value.display_name
  combiner     = each.value.combiner

  # Dynamic block for conditions, allowing multiple conditions per policy
  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name

      # Condition Threshold for metric-based alerts
      condition_threshold {
        filter   = conditions.value.filter
        duration = conditions.value.duration

        # --- THIS IS THE CORRECTED PART ---
        # threshold and comparison must be inside trigger_value block
        trigger_value {
          comparison = conditions.value.comparison
          threshold  = conditions.value.threshold
        }
        # --- END CORRECTED PART ---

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
        # This 'trigger' block here is for the overall alert policy's conditions,
        # often used with absent conditions or percent-of-total calculations.
        # It's distinct from 'trigger_value' for the threshold.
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
  notification_channels = try(each.value.notification_channels, [])

  # Optional: Documentation to include in the alert notification
  dynamic "documentation" {
    for_each = try(each.value.documentation, [])
    content {
      content   = documentation.value.content
      mime_type = lookup(documentation.value, "mime_type", "text/markdown")
    }
  }

  enabled = try(each.value.enabled, true) # Policy enabled by default
}