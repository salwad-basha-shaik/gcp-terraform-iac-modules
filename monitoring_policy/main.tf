resource "google_monitoring_alert_policy" "alert_policies" {
  for_each   = var.monitoring_alert_policies
  project    = var.project_id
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
        for_each = [1] # single block
        content {
          filter          = conditions.value.filter_template
          duration        = conditions.value.duration
          comparison      = conditions.value.comparison
          threshold_value = conditions.value.threshold
          aggregations    = try(conditions.value.aggregations, [])
          trigger         = try(conditions.value.trigger, [])
        }
      }
    }
  }

  labels = var.labels
}