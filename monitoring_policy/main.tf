variable "monitoring_alert_policy_overrides" {
  description = "List of policy overrides keyed by file name."
  type = list(object({
    name           = string
    duration       = string
    threshold      = number
  }))
}

variable "project_id" { type = string }
variable "email_channel_id" { type = string }

locals {
  base_policies = {
    for p in var.monitoring_alert_policy_overrides :
    p.name => yamldecode(file("${path.module}/policies/${p.name}.yaml"))
  }

  merged_policies = [
    for override in var.monitoring_alert_policy_overrides : merge(
      local.base_policies[override.name],
      {
        conditions = [
          for cond in local.base_policies[override.name].conditions : merge(
            cond,
            {
              duration = override.duration
              threshold = override.threshold
              filter_template = replace(
                replace(
                  cond.filter_template,
                  "{{PROJECT_ID}}",
                  var.project_id
                ),
                "{{EMAIL_CHANNEL_ID}}",
                var.email_channel_id
              )
            }
          )
        ],
        notification_channels = [
          replace(
            local.base_policies[override.name].notification_channels[0],
            "{{EMAIL_CHANNEL_ID}}",
            var.email_channel_id
          )
        ]
      }
    )
  ]
}

resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = { for p in local.merged_policies : p.display_name => p }

  display_name          = each.value.display_name
  project               = var.project_id
  combiner              = each.value.combiner
  conditions            = each.value.conditions
  notification_channels = each.value.notification_channels
  documentation {
    content   = each.value.documentation.content
    mime_type = each.value.documentation.mime_type
  }
  enabled               = each.value.enabled
}