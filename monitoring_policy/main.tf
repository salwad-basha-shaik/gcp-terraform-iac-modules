locals {
  policy_names = [for p in var.monitoring_alert_policy : p.name]

  # Extract the inner object using the top-level key
  policies_map = {
    for name in local.policy_names :
    name => yamldecode(file("${path.module}/policies/${name}.yaml"))[name]
  }
}

resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = local.policies_map

  display_name = each.value.display_name
  combiner     = each.value.combiner
  enabled      = each.value.enabled
  project      = var.project_id

  dynamic "conditions" {
    for_each = each.value.conditions
    content {
      display_name = conditions.value.display_name
      condition_threshold {
        filter          = replace(replace(conditions.value.filter_template, "{{PROJECT_ID}}", var.project_id), "{{EMAIL_CHANNEL_ID}}", join(",", var.email_channel_id))
        duration        = conditions.value.duration
        comparison      = conditions.value.comparison
        threshold_value = conditions.value.threshold

        dynamic "aggregations" {
          for_each = try(conditions.value.aggregations, [])
          content {
            alignment_period   = aggregations.value.alignment_period
            per_series_aligner = aggregations.value.per_series_aligner
            group_by_fields    = try(aggregations.value.group_by_fields, null)
            # reducer is NOT supported by Terraform provider, so remove it
          }
        }
      }
    }
  }

  notification_channels = [for nc in each.value.notification_channels : replace(replace(nc, "{{PROJECT_ID}}", var.project_id), "{{EMAIL_CHANNEL_ID}}", join(",", var.email_channel_id))]

  # Only one documentation block is allowed
  documentation {
    content   = try(each.value.documentation.content, null)
    mime_type = try(each.value.documentation.mime_type, "text/markdown")
  }
}