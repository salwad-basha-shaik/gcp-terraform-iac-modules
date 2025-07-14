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

  project      = local.project_id # Reference the newly created project
  display_name = each.value.display_name
  combiner     = each.value.combiner

  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name

      condition_threshold {
        filter     = "metric.type=\"${conditions.value.metric_type}\" resource.type=\"${conditions.value.resource_type}\" resource.label.\"project_id\"=\"${local.project_id}\""
        filter     = "${conditions.value.base_filter} resource.label.\"project_id\"=\"${local.project_id}\"" 
        filter = replace(conditions.value.filter_template, "{{PROJECT_ID}}", local.project_id)

        duration   = conditions.value.duration
        comparison = conditions.value.comparison
        threshold  = conditions.value.threshold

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

  notification_channels = try(each.value.notification_channels, [])
  dynamic "documentation" {
    for_each = try(each.value.documentation, [])
    content {
      content   = documentation.value.content
      mime_type = lookup(documentation.value, "mime_type", "text/markdown")
    }
  }
  enabled = try(each.value.enabled, true)
}