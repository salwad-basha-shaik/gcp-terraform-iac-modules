locals {
  default_combiner                         = "OR"
  default_comparison                       = "COMPARISON_GT"
  default_duration                         = "0s"
  default_trigger_count                    = 1
  default_auto_close                       = "86400s" # 24h
  default_notification_rate_limit_period = "900s" # 1h
  default_evaluation_interval              = "30s"
  default_fallback_notification_channels = []
}

resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = {
    for pair in flatten([
      for project_id, project_config in var.projects : [
        for alert_name, alert in var.policies : {
          project_id           = project_id
          notification_channels = project_config.notification_channels
          alert_name           = alert_name
          alert                = alert
        }
      ]
    ]) : "${pair.project_id}-${pair.alert_name}" => pair
  }

  project             = each.value.project_id
  display_name        = each.value.alert.displayName
  enabled             = try(each.value.alert.enabled, true)
  combiner            = try(each.value.alert.combiner, local.default_combiner)
  user_labels         = merge(var.default_user_labels, try(each.value.alert.user_labels, {}))
  severity            = try(each.value.alert.severity, "")
  notification_channels = concat(each.value.notification_channels, var.fallback_notification_channels)

  dynamic "conditions" {
    for_each = try(each.value.alert.conditions, [])
    content {
      display_name = conditions.value.displayName

      dynamic "condition_threshold" {
        for_each = try([conditions.value.conditionThreshold], [])
        content {
          comparison            = try(condition_threshold.value.comparison, local.default_comparison)
          filter                = try(condition_threshold.value.filter, null)
          threshold_value       = try(condition_threshold.value.thresholdValue, null)
          duration              = try(condition_threshold.value.duration, local.default_duration)
          denominator_filter    = try(condition_threshold.value.denominatorFilter, null)
          evaluation_missing_data = try(condition_threshold.value.evaluationMissingData, null)

          dynamic "aggregations" {
            for_each = try(condition_threshold.value.aggregations, [])
            content {
              alignment_period     = try(aggregations.value.alignmentPeriod, null)
              per_series_aligner   = try(aggregations.value.perSeriesAligner, null)
              cross_series_reducer = try(aggregations.value.crossSeriesReducer, null)
              group_by_fields      = try(aggregations.value.groupByFields, [])
            }
          }

          trigger {
            count   = try(condition_threshold.value.trigger.count, local.default_trigger_count)
            percent = try(condition_threshold.value.trigger.percent, null)
          }
        }
      }

      dynamic "condition_absent" {
        for_each = try([conditions.value.conditionAbsent], [])
        content {
          duration = try(condition_absent.value.duration, null)
          filter   = try(condition_absent.value.filter, null)

          dynamic "aggregations" {
            for_each = try(condition_absent.value.aggregations, [])
            content {
              alignment_period     = try(aggregations.value.alignmentPeriod, null)
              per_series_aligner   = try(aggregations.value.perSeriesAligner, null)
            }
          }

          trigger {
            count = try(condition_absent.value.trigger.count, local.default_trigger_count)
          }
        }
      }
    }
  }

  alert_strategy {
    auto_close = try(each.value.alert.alertStrategy.autoClose, local.default_auto_close)

    dynamic "notification_rate_limit" {
      for_each = try([each.value.alert.alertStrategy.notificationRateLimit], [])
      content {
        period = try(notification_rate_limit.value.period, local.default_notification_rate_limit_period)
      }
    }
    notification_channel_strategy {
      notification_channel_names = concat(each.value.notification_channels, var.fallback_notification_channels)
      renotify_interval = "3600s"
    }

  }

  documentation {
    mime_type = try(each.value.alert.documentation.mimeType, "text/markdown")
    content   = try(each.value.alert.documentation.content, " ")
    subject   = try(each.value.alert.documentation.subject, null)
  }
}
