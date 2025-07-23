# --------------------------------------------------------------
# Google Cloud Project Creation
# --------------------------------------------------------------
resource "google_project" "new_project" {
  name            = var.project_name
  project_id      = var.project_id
  org_id          = var.use_organization ? var.org_id : null
  folder_id       = var.use_organization ? null : (var.parent_type == "folders" ? var.parent_folder_id : null)
  billing_account = var.billing_account
  labels = merge(var.labels, {
    environment = var.environment
  })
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
  _policies_dir_path_tf = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"
  _all_available_policy_filenames = fileset(local._policies_dir_path_tf, "*.yaml")

  # This map holds all parsed base policy definitions, keyed by their filename (without .yaml)
  _parsed_raw_policies_by_name = {
    for filename in local._all_available_policy_filenames :
    trimsuffix(basename(filename), ".yaml") => yamldecode(file("${local._policies_dir_path_tf}/${filename}"))
  }

  # --- STEP 1: Merge raw overrides with base policy data for easier access ---
  _merged_policy_data = {
    for policy_name, policy_config_override_raw in { for p in var.monitoring_alert_policies : p.name => p } : policy_name =>
      merge(
        policy_config_override_raw,
        {
          _base = try(local._parsed_raw_policies_by_name[policy_name], {})
        }
      )
  }

  # --- STEP 2: Transform merged data into the final policy objects for the module (FLAT CONDITIONS, FILTER OUT INVALID) ---
  transformed_monitoring_alert_policies_for_child = {
    for policy_name, policy_data in local._merged_policy_data : policy_name => {
      display_name  = try(policy_data.display_name, policy_data._base.display_name)
      combiner      = try(policy_data.combiner, policy_data._base.combiner)
      enabled       = try(policy_data.enabled, policy_data._base.enabled, true)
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
      )

      notification_channels = try(
        policy_data.notification_channels,
        flatten([
          for channel_ref_template in try(policy_data._base.notification_channels, []) :
          channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
        ])
      )

      conditions = [
        for base_condition in try(policy_data._base.conditions, []) : {
          # Merge base and override for all fields, but fallback to "" for strings and null for numbers to avoid coalesce errors
          display_name = trim(try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).display_name, ""))

          name = try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).name, null)

          comparison = trim(try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).comparison, ""))

          duration = trim(try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).duration, ""))

          filter_template = trim(try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).filter, try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).filter_template, "")))

          threshold = try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).threshold_value, try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).threshold, null))

          aggregations = try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).aggregations, [])

          trigger = try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).trigger, [])
        }
        # Only include condition if required fields are present and valid
        if length(trim(try(merge(
              base_condition,
              try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
            ).comparison, ""))) > 0
        && length(trim(try(merge(
              base_condition,
              try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
            ).duration, ""))) > 0
        && length(trim(try(merge(
              base_condition,
              try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
            ).filter, try(merge(
              base_condition,
              try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
            ).filter_template, "")))) > 0
        && (
          can(try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).threshold_value, try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).threshold, null)))
          && try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).threshold_value, try(merge(
            base_condition,
            try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})
          ).threshold, null)) != null
        )
      ]
    }
  }
}

output "debug_monitoring_data" {
  value = local.transformed_monitoring_alert_policies_for_child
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