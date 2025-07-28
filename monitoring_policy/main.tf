locals {
  # Read the list of alert policy names from project.yaml
  project_config = yamldecode(file("${path.module}/project.yaml"))
  policy_names   = [for p in local.project_config.monitoring_alert_policy : p.name]

  # Dynamically load each policy YAML file into a map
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
        # Replace template variables in filter_template
        filter          = replace(replace(conditions.value.filter_template, "{{PROJECT_ID}}", var.project_id), "{{EMAIL_CHANNEL_ID}}", var.email_channel_id)
        duration        = conditions.value.duration
        comparison      = conditions.value.comparison
        threshold_value = conditions.value.threshold

        dynamic "aggregations" {
          for_each = try(conditions.value.aggregations, [])
          content {
            alignment_period     = aggregations.value.alignment_period
            per_series_aligner   = aggregations.value.per_series_aligner
            reducer              = try(aggregations.value.reducer, null)
            group_by_fields      = try(aggregations.value.group_by_fields, null)
          }
        }
      }
    }
  }

  # Replace template variables in notification_channels
  notification_channels = [for nc in each.value.notification_channels : replace(replace(nc, "{{PROJECT_ID}}", var.project_id), "{{EMAIL_CHANNEL_ID}}", var.email_channel_id)]

  dynamic "documentation" {
    for_each = each.value.documentation
    content {
      content   = documentation.value.content
      mime_type = documentation.value.mime_type
    }
  }
}