locals {
  merged_policies = var.monitoring_alert_policy
}

resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = { for p in local.merged_policies : p.name => p }

  display_name = each.value.name
  project      = var.project_id
  combiner     = "OR"
  enabled      = true

  # Single condition block per resource
  condition {
    display_name = "Auto Condition for ${each.value.name}"
    condition_threshold {
      filter          = "metric.type=\"compute.googleapis.com/instance/cpu/utilization\"" # <-- Replace with your filter logic
      duration        = each.value.duration
      comparison      = "COMPARISON_GT"
      threshold_value = each.value.threshold

      aggregations {
        alignment_period   = each.value.duration
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [var.email_channel_id]
  documentation {
    content   = "Auto-generated alert for ${each.value.name}"
    mime_type = "text/markdown"
  }
}