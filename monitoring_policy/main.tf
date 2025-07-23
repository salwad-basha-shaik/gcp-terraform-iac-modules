resource "google_monitoring_alert_policy" "alert_policies" {
  for_each     = var.monitoring_alert_policies
  project      = var.project_id
  display_name = each.value.display_name
  combiner     = each.value.combiner
  enabled      = each.value.enabled

  dynamic "documentation" {
    for_each = length(each.value.documentation) > 0 ? [each.value.documentation] : []
    content {
      content = documentation.value
    }
  }

  notification_channels = each.value.notification_channels

  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name

      dynamic "condition_threshold" {
        for_each = [1]
        content {
          filter          = try(conditions.value.filter_template, conditions.value.filter)
          duration        = conditions.value.duration
          comparison      = conditions.value.comparison
          threshold_value = conditions.value.threshold_value != null ? conditions.value.threshold_value : conditions.value.threshold

          dynamic "aggregations" {
            for_each = try(conditions.value.aggregations, [])
            content {
              alignment_period      = try(aggregations.value.alignment_period, null)
              per_series_aligner    = try(aggregations.value.per_series_aligner, null)
              cross_series_reducer  = try(aggregations.value.cross_series_reducer, null)
              group_by_fields       = try(aggregations.value.group_by_fields, null)
            }
          }

          dynamic "trigger" {
            for_each = length(try(conditions.value.trigger, [])) > 0 ? [conditions.value.trigger] : []
            content {
              count   = try(trigger.value[0].count, null)
              percent = try(trigger.value[0].percent, null)
            }
          }
        }
      }
    }
  }
}