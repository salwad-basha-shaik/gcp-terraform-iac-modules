resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = { for p in local.merged_policies : p.display_name => p }

  display_name          = each.value.display_name
  project               = var.project_id
  combiner              = each.value.combiner

  # Use dynamic block for conditions
  dynamic "condition" {
    for_each = each.value.conditions
    content {
      display_name = condition.value.display_name
      condition_threshold {
        filter          = condition.value.filter_template
        duration        = condition.value.duration
        comparison      = condition.value.comparison
        threshold_value = condition.value.threshold
        aggregations {
          alignment_period   = condition.value.aggregations[0].alignment_period
          per_series_aligner = condition.value.aggregations[0].per_series_aligner
        }
      }
      # Add other fields as needed!
    }
  }

  notification_channels = each.value.notification_channels

  documentation {
    content   = each.value.documentation.content
    mime_type = each.value.documentation.mime_type
  }
  enabled               = each.value.enabled
}