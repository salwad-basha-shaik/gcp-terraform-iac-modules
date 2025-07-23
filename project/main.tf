# --------------------------------------------------------------
# Google Cloud Project Creation
# --------------------------------------------------------------
resource "google_project" "new_project" {
  name            = var.project_name
  project_id      = var.project_id
  org_id          = var.use_organization ? var.org_id : null
  folder_id       = var.use_organization ? null : (var.parent_type == "folders" ? var.parent_folder_id : null)
  billing_account = var.billing_account
  labels          = merge(var.labels, { environment = var.environment })
}

# --------------------------------------------------------------
# Define ALL local variables in a single locals block
# --------------------------------------------------------------
locals {
  project_id = google_project.new_project.project_id

  all_email_notification_channel_ids = [
    for k, v in google_monitoring_notification_channel.email_notification_channels : v.id
  ]

  # --- Policy Loading ---
  _policies_dir_path_tf           = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"
  _all_available_policy_filenames = fileset(local._policies_dir_path_tf, "*.yaml")

  _parsed_raw_policies_by_name = {
    for filename in local._all_available_policy_filenames :
      trimsuffix(basename(filename), ".yaml") => yamldecode(file("${local._policies_dir_path_tf}/${filename}"))
  }

  _merged_policy_data = {
    for policy in var.monitoring_alert_policies :
      policy.name => merge(
        policy,
        { _base = try(local._parsed_raw_policies_by_name[policy.name], {}) }
      )
  }

  transformed_monitoring_alert_policies_for_child = {
    for policy_name, policy_data in local._merged_policy_data : policy_name => {
      display_name  = try(policy_data.display_name, policy_data._base.display_name),
      combiner      = try(policy_data.combiner, policy_data._base.combiner),
      enabled       = try(policy_data.enabled, policy_data._base.enabled, true),
      documentation = tostring(
        try(
          policy_data.documentation,
          (
            can(policy_data._base.documentation[0])
            ? policy_data._base.documentation[0]
            : policy_data._base.documentation
          ),
          ""
        )
      ),
      notification_channels = try(
        policy_data.notification_channels,
        flatten([
          for channel_ref_template in try(policy_data._base.notification_channels, []) :
            channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
        ])
      ),
      conditions_flat = [
        for base_condition in try(policy_data._base.conditions, []) :
          merge(base_condition, try(base_condition.condition_threshold, {}))
      ],
      conditions = [
        for cond in local.transformed_monitoring_alert_policies_for_child[policy_name].conditions_flat :
        {
          display_name = try(
            (try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).display_name,
            cond.display_name
          )
          name = try(cond.name, null)
          comparison = coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).comparison, null),
            try(cond.comparison, null),
            ""
          )
          duration = coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).duration, null),
            try(cond.duration, null),
            ""
          )
          filter_template = coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).filter_template, null),
            try(cond.filter_template, null),
            ""
          )
          threshold = coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).threshold_value, null),
            try(cond.threshold, null),
            null
          )
          aggregations = coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).aggregations, null),
            try(cond.aggregations, null),
            []
          )
          trigger = coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).trigger, null),
            try(cond.trigger, null),
            null
          )
        }
        if coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).comparison, null),
            try(cond.comparison, null),
            ""
          ) != "" &&
          coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).duration, null),
            try(cond.duration, null),
            ""
          ) != "" &&
          coalesce(
            try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).filter_template, null),
            try(cond.filter_template, null),
            ""
          ) != "" &&
          (
            can(
              try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).threshold_value, null)
            ) &&
            coalesce(
              try((try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[cond.display_name], {})).threshold_value, null),
              try(cond.threshold, null),
              null
            ) != null
          )
      ]
    }
  }
}

output "debug_monitoring_data" {
  value = local.transformed_monitoring_alert_policies_for_child
}

output "debug_raw_policy" {
  value = local._parsed_raw_policies_by_name
}

# --------------------------------------------------------------
# Enable Google Cloud APIs for the Project
# --------------------------------------------------------------
resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services)
  project  = local.project_id
  service  = each.key
  disable_on_destroy = false
  depends_on = [
    google_project.new_project
  ]
}

# --------------------------------------------------------------
# Google Cloud Monitoring Notification Channels
# --------------------------------------------------------------
resource "google_monitoring_notification_channel" "email_notification_channels" {
  for_each = toset(var.email_notification_recipient)

  project      = local.project_id
  display_name = "${var.email_notification_display_name} - ${each.key}"
  type         = "email"
  labels = {
    "email_address" = each.key
  }

  enabled = true

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}

# --------------------------------------------------------------
# Call the Google Cloud Monitoring Alert Policy Module
# --------------------------------------------------------------
module "gcp_alert_policies" {
  source = "../monitoring_policy"

  project_id                = local.project_id
  monitoring_alert_policies = local.transformed_monitoring_alert_policies_for_child

  labels                = var.labels
  mandatory_labels_keys = keys(var.labels)

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}