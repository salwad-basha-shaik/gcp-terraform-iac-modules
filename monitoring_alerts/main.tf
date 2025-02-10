locals {
  default_combiner                       = "OR"
  default_comparison                     = "COMPARISON_GT"
  default_duration                       = "0s"
  default_trigger_count                  = 1
  default_auto_close                     = "86400s" # 24h
  default_notification_rate_limit_period = "900s"   # 1h
  default_evaluation_interval            = "30s"
  fallback_notification_channels         = [for nc in var.fallback_notification_channels : try(var.notification_channel_ids[nc], nc)]
}

resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = { for alert in var.policies : alert.displayName => alert }

  project      = var.project
  display_name = each.value.displayName
  enabled      = try(each.value.enabled, true)
  combiner     = try(each.value.combiner, local.default_combiner)
  user  = merge(var.default_user_labels, try(each.value.user_labels, {}))
 severity     = try(each.value.severity, "")

  # Use notification_channels or fallback_notification_channels else []
  notification_channels = try(
    [for nc in each.value.notification_channels : try(var.notification_channel_ids[nc], nc)],
    local.fallback_notification_channels,
  )

  dynamic "conditions" {
    for_each = try(each.value.conditions, [])
    content {
      display_name = conditions.value.displayName

      # Handle condition_threshold
      dynamic "condition_threshold" {
        for_each = try([conditions.value.conditionThreshold], [])
        content {
          comparison              = try(condition_threshold.value.comparison, local.default_comparison)
          filter                  = try(condition_threshold.value.filter, null          threshold_value         = try(condition_threshold.value.thresholdValue, null)
          duration                = try(condition_threshold.value.duration, local.default_duration)
          denominator_filter      = try(condition_threshold.value.denominatorFilter, null)
          evaluation_missing_data = try(condition_threshold.value.evaluationMissingData, null)

          dynamic "aggregations" {
            for_each = try(condition_threshold.value.aggregations, [])
            content {
              alignment_period     = try(aggregations.value.alignmentPeriod, null)
              per_series_aligner   = try(aggregations.value.perSeriesAligner, null)
              cross_reducer = try(aggregations.value.crossSeriesReducer, null)
              group_by_fields      = try(aggregations.value.groupByFields, [])
            }
          }

          trigger {
            count   = try(condition_threshold.value.trigger.count, local.default_trigger_count)
            percent = try(condition_threshold.value.trigger.percent, null)
          }
        }
      }

      # Handle condition_absent
      dynamic "condition_absent" {
        for_each = try([conditions.value.conditionAbsent], [])
        content {
          duration = condition_absent.value.duration
          filter   = try(condition_absent.value.filter, "")

          dynamic "trigger" {
            for_each = try([condition_absent.value.trigger], [])
            content {
              count   = try(trigger.value.count, null)
              percent = try(trigger.value.percent, null)
            }
          }

          dynamic "aggregations" {
            for_each = try(condition_absent.value.aggregations, [])
            content {
              alignment_period     = try(aggregations.value.alignmentPeriod, null)
              per_series_aligner   = try(aggregations.value.perSeriesAligner, null)
              cross_series_reducer = try(aggregations.value.crossSeriesReducer, null)
              group_by_fields      = try(aggregations.value.groupByFields, [])
            }
          }
        }
      }
    }
  }

  alert_strategy {
    auto_close = try(each.value.alertStrategy.autoClose, local.default_auto_close)

    dynamic "notification_rate_limit" {
      for_each = try([each.value.alertStrategy.notificationRateLimit], [])
      content {
        period = try(notification_rate_limit.value.period, local.default_auto_close)
      }
    }
  }

  documentation {
    mime_type = try(each.value.documentation.mimeType, "text/markdown")
    content   = try(each.value.documentation.content, " ")
    subject   = try(each.value.documentation.subject, null)
  }
}
