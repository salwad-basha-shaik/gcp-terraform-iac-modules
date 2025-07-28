resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = { for p in local.merged_policies : p.display_name => p }

  display_name          = each.value.display_name
  project               = var.project_id
  combiner              = each.value.combiner
  notification_channels = each.value.notification_channels
  enabled               = each.value.enabled

  documentation {
    content   = each.value.documentation.content
    mime_type = each.value.documentation.mime_type
  }

  dynamic "condition" {
    for_each = each.value.conditions
    content {
      display_name = condition.value.display_name

      condition_threshold {
        filter          = condition.value.condition_threshold.filter
        duration        = condition.value.condition_threshold.duration
        comparison      = condition.value.condition_threshold.comparison
        threshold_value = condition.value.condition_threshold.threshold_value

        dynamic "aggregations" {
          for_each = try(condition.value.condition_threshold.aggregations, [])
          content {
            alignment_period   = aggregations.value.alignment_period
            per_series_aligner = aggregations.value.per_series_aligner
          }
        }
      }
    }
  }
}