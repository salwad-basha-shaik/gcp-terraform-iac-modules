resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  #folder_id  = "${var.parent_type}/${var.parent_folder_id}"
  org_id    = var.use_organization ? var.org_id : null
  folder_id = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account     = var.billing_account
  labels     = merge(var.labels, { created_by = "iac_tool_ran_by_ccoe_team" })
}

# enabling apis

resource "google_project_service" "example" {
  for_each = toset(var.services_to_enable)
  
  project = google_project.new_project.project_id
  service = each.value
  disable_dependent_services = true
}

resource "time_sleep" "wait_120_seconds" {
  create_duration = "120s"
}

resource "google_project_iam_member" "dataflow_service_exec" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  role    = "organizations/177206826703/roles/gcp_role_hlx_ge_default_sa_dataflow_service_exec_allenv_access"
  member  = "serviceAccount:service-${google_project.new_project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "gcf-admin-robot" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_gcf_admin_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@gcf-admin-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "serverless-robot" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_serverless_robot_prod_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@serverless-robot-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "cloudcomposer-accounts" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_composer_accounts_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@cloudcomposer-accounts.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "container-engine-robot" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_container_eng_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@container-engine-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "compute-engine-account" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])
  role   = each.value
  member = "serviceAccount:${google_project.new_project.number}-compute@developer.gserviceaccount.com"
}

resource "google_project_iam_member" "dataflow_service_exec_svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_120_seconds]
  role    = "organizations/177206826703/roles/gcp_role_hlx_ge_default_sa_dataflow_service_exec_allenv_access"
  member  = "serviceAccount:service-${google_project.new_project.number}@dataflow-service-producer-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "gcf-admin-robot-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_gcf_admin_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@gcf-admin-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "serverless-robot-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_serverless_robot_prod_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@serverless-robot-prod.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "cloudcomposer-accounts-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_composer_accounts_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@cloudcomposer-accounts.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "container-engine-robot-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_120_seconds]
  role   = "organizations/177206826703/roles/gcp_role_hlx_ge_container_eng_robot_deployment_allenv_access"
  member = "serviceAccount:service-${google_project.new_project.number}@container-engine-robot.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "compute-engine-account-svc" {
  project = var.svc_project_id
  depends_on = [time_sleep.wait_120_seconds]
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])
  role   = each.value
  member = "serviceAccount:${google_project.new_project.number}-compute@developer.gserviceaccount.com"
}

resource "google_project_iam_member" "dataform-account" {
  project = google_project.new_project.project_id
  depends_on = [time_sleep.wait_120_seconds]
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])
  role   = each.value
  member = "serviceAccount:service-${google_project.new_project.number}@gcp-sa-dataform.iam.gserviceaccount.com"
}

#notification channel

resource "google_monitoring_notification_channel" "notification_channel" {
  count = var.module_enabled ? 1 : 0

  project = google_project.new_project.project_id
  display_name = var.notification_channel_display_name != null ? var.notification_channel_display_name : "${upper(var.type)} Notification Channel"

  description = var.notification_channel_description
  type        = var.type
  enabled     = var.enabled
  labels      = var.nc_labels
  user_labels = var.user_labels

  dynamic "sensitive_labels" {
    for_each = var.sensitive_labels != null ? [var.sensitive_labels] : []

    content {
      auth_token  = try(sensitive_labels.value.auth_token, null)
      password    = try(sensitive_labels.value.password, null)
      service_key = try(sensitive_labels.value.service_key, null)
    }
  }

  dynamic "timeouts" {
    for_each = try([var.module_timeouts.google_monitoring_notification_channel], [])

    content {
      create = try(timeouts.value.create, null)
      update = try(timeouts.value.update, null)
      delete = try(timeouts.value.delete, null)
    }
  }

  depends_on = [var.module_depends_on]
}


#metrics

resource "google_logging_metric" "main" {
  for_each = var.metrics

  name        = each.value.name
  project     = google_project.new_project.project_id
  filter      = each.value.filter
  description = lookup(each.value, "description", null) # Use lookup for optional description

  dynamic "metric_descriptor" {
    # Only create metric_descriptor block if it's provided in the variable
    for_each = length(keys(lookup(each.value, "metric_descriptor", {}))) == 0 ? [] : [each.value.metric_descriptor]

    content {
      unit         = lookup(metric_descriptor.value, "unit", null)
      value_type   = metric_descriptor.value.value_type
      metric_kind  = metric_descriptor.value.metric_kind
      display_name = lookup(metric_descriptor.value, "display_name", "")

      dynamic "labels" {
        # Only create labels block if labels are provided within the metric_descriptor
        for_each = lookup(metric_descriptor.value, "labels", [])

        content {
          key         = labels.value.key
          description = lookup(labels.value, "description", null)
          value_type  = lookup(labels.value, "value_type", null)
        }
      }
    }
  }
}

#monitoring policies

locals {
  default_combiner                       = "OR"
  default_comparison                     = "COMPARISON_GT"
  default_duration                       = "0s"
  default_trigger_count                  = 1
  default_auto_close                     = "86400s" # 24h
  default_notification_rate_limit_period = "900s"   # 1h
  default_evaluation_interval            = "30s"
  #fallback_notification_channels         = [for nc in var.fallback_notification_channels : try(var.notification_channel_ids[nc], nc)]
}

resource "google_monitoring_alert_policy" "alert_policy" {
  for_each = { for alert in var.policies : alert.displayName => alert }

  project      = google_project.new_project.project_id
  display_name = each.value.displayName
  enabled      = try(each.value.enabled, true)
  combiner     = try(each.value.combiner, local.default_combiner)
  user_labels  = merge(var.default_user_labels, try(each.value.user_labels, {}))
  #severity     = try(each.value.severity, "")

  # Use notification_channels or fallback_notification_channels else []
  #notification_channels = try(
    #[for nc in each.value.notification_channels : try(var.notification_channel_ids[nc], nc)],
    #local.fallback_notification_channels,
  #)
  notification_channels = (
    length(try(each.value.notification_channels, [])) > 0 ?
    [for nc in each.value.notification_channels : try(var.notification_channel_ids[nc], nc)] :
    (var.module_enabled ? [google_monitoring_notification_channel.notification_channel[0].id] : [])
  )

  dynamic "conditions" {
    for_each = try(each.value.conditions, [])
    content {
      display_name = conditions.value.displayName

      dynamic "condition_threshold" {
        for_each = try([conditions.value.conditionThreshold], [])
        content {
          comparison              = try(condition_threshold.value.comparison, local.default_comparison)
          filter                  = try(condition_threshold.value.filter, null)
          threshold_value         = try(condition_threshold.value.thresholdValue, null)
          duration                = try(condition_threshold.value.duration, local.default_duration)
          denominator_filter      = try(condition_threshold.value.denominatorFilter, null)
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
            # handle condition_absent similar to condition_threshold
            duration = try(condition_absent.value.duration, null)
            filter   = try(condition_absent.value.filter, null)

            dynamic "aggregations" {
               for_each = try(condition_absent.value.aggregations, [])
               content {
                 alignment_period   = try(aggregations.value.alignmentPeriod, null)
                 per_series_aligner  = try(aggregations.value.perSeriesAligner, null)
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
    #subject   = try(each.value.documentation.subject, null)
  }
}
