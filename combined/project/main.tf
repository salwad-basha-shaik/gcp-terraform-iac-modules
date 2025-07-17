resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  #folder_id  = "${var.parent_type}/${var.parent_folder_id}"
  org_id    = var.use_organization ? var.org_id : null
  folder_id = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account     = var.billing_account
  labels     = merge(var.labels, { created_by = "iac_tool_ran_by_ccoe_team" })
}

resource "google_project_service" "example" {
  for_each = toset(var.services_to_enable)
  
  project = google_project.new_project.project_id
  service = each.value
  disable_dependent_services = true
}

resource "time_sleep" "wait_120_seconds" {
  create_duration = "120s"
}


resource "google_monitoring_notification_channel" "notification_channel" {
  count = var.module_enabled ? 1 : 0

  project = var.project
  display_name = var.notification_channel_display_name != null ? var.notification_channel_display_name : "${upper(var.type)} Notification Channel"

  description = var.notification_channel_description
  type        = var.type
  enabled     = var.enabled
  labels      = var.nc_labels
  user_labels = var.user_labels

  dynamic "sensitive_labels" {
    for_each = var.sensitive_labels != null ? [var.sensitive_labels] : []

    content {
      auth_token  = try(sensitive_labels.value.auth_token, null)
      password    = try(sensitive_labels.value.password, null)
      service_key = try(sensitive_labels.value.service_key, null)
    }
  }

  dynamic "timeouts" {
    for_each = try([var.module_timeouts.google_monitoring_notification_channel], [])

    content {
      create = try(timeouts.value.create, null)
      update = try(timeouts.value.update, null)
      delete = try(timeouts.value.delete, null)
    }
  }

  depends_on = [var.module_depends_on]
}



resource "google_logging_metric" "main" {
  for_each = var.metrics

  name        = each.value.name
  project     = google_project.new_project.project_id
  filter      = each.value.filter
  description = lookup(each.value, "description", null) # Use lookup for optional description

  dynamic "metric_descriptor" {
    # Only create metric_descriptor block if it's provided in the variable
    for_each = length(keys(lookup(each.value, "metric_descriptor", {}))) == 0 ? [] : [each.value.metric_descriptor]

    content {
      unit         = lookup(metric_descriptor.value, "unit", null)
      value_type   = metric_descriptor.value.value_type
      metric_kind  = metric_descriptor.value.metric_kind
      display_name = lookup(metric_descriptor.value, "display_name", "")

      dynamic "labels" {
        # Only create labels block if labels are provided within the metric_descriptor
        for_each = lookup(metric_descriptor.value, "labels", [])

        content {
          key         = labels.value.key
          description = lookup(labels.value, "description", null)
          value_type  = lookup(labels.value, "value_type", null)
        }
      }
    }
  }
}