# modules/gcp_monitoring_alert_policy/main.tf

# --------------------------------------------------------------
# Google Cloud Monitoring Alert Policies
# --------------------------------------------------------------
resource "google_monitoring_alert_policy" "alert_policies" {
  for_each = var.monitoring_alert_policies

  project      = var.project_id
  display_name = each.value.display_name
  combiner     = each.value.combiner

  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name

      condition_threshold {
        # Note: We pass project_id as a variable, no need for replace() here
        filter        = conditions.value.filter_template # filter_template is now directly the filter
        duration      = conditions.value.duration
        comparison    = conditions.value.comparison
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