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
  # --- Policy Loading and Filtering ---
  _policies_dir_path_tf           = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"
  _all_available_policy_filenames = fileset(local._policies_dir_path_tf, "*.yaml")
  _available_policy_names = [
    for f in local._all_available_policy_filenames :
      trimsuffix(basename(f), ".yaml")
  ]

  _parsed_raw_policies_by_name = {
    for filename in local._all_available_policy_filenames :
      trimsuffix(basename(filename), ".yaml") => yamldecode(file("${local._policies_dir_path_tf}/${filename}"))
  }

  # Only include policies where 'name' matches a file in the directory
  _merged_policy_data = {
    for ap in var.monitoring_alert_policies : ap.name => merge(
      try(local._parsed_raw_policies_by_name[ap.name], {}),
      ap
    )
    if contains(local._available_policy_names, ap.name)
  }

  monitoring_alert_conditions_flat = {
    for policy_name, policy_data in local._merged_policy_data :
      policy_name => [
        for base_condition in try(policy_data.conditions, []) :
          merge(base_condition, try(base_condition.condition_threshold, {}))
      ]
  }

  transformed_monitoring_alert_policies_for_child = {
    for policy_name, policy_data in local._merged_policy_data : policy_name => {
      display_name  = try(policy_data.display_name, null)
      combiner      = try(policy_data.combiner, null)
      enabled       = try(policy_data.enabled, true)
      documentation = tostring(try(
        policy_data.documentation,
        try(policy_data.documentation[0], ""),
        ""
      ))

      notification_channels = try(
        policy_data.notification_channels,
        []
      )

      conditions = [
        for cond in local.monitoring_alert_conditions_flat[policy_name] : merge(
          cond,
          try(
            {
              for ov in try(policy_data.condition_overrides, []) :
                ov.display_name => ov
            }[cond.display_name],
            {}
          )
        )
      ]
    }
  }
}

# --------------------------------------------------------------
# Enable Google Cloud APIs for the Project
# --------------------------------------------------------------
resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services)
  project  = google_project.new_project.project_id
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

  project      = google_project.new_project.project_id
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

  project_id                = google_project.new_project.project_id
  monitoring_alert_policies = local.transformed_monitoring_alert_policies_for_child

  labels                = var.labels
  mandatory_labels_keys = keys(var.labels)

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}