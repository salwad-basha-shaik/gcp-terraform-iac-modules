# modules/project/main.tf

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


  # --- TRANSFORMED POLICIES TO PASS TO THE ALERT POLICY MODULE (WITH OVERRIDES) ---
  transformed_monitoring_alert_policies_for_child = {
    # First, convert the list 'var.monitoring_alert_policies' into a map for easier lookup by 'name'.
    # policy_name is the key (e.g., "gce-instance-stopped-alert")
    # policy_config_override is the override object from var.monitoring_alert_policies for that policy.
    for policy_name, policy_config_override in { for p in var.monitoring_alert_policies : p.name => p } : policy_name => (
      # Get the base policy definition from the parsed YAML files.
      # If no base policy YAML exists for this name, default to an empty map.
      # This 'base_policy_data' will serve as the default values.
      base_policy_data = try(local._parsed_raw_policies_by_name[policy_name], {})

      # Now, merge base_policy_data with the override data from project.yaml (policy_config_override).
      # IMPORTANT: The second argument to merge wins on conflict.
      # This means fields present in the second argument (our explicit overrides)
      # will take precedence over fields from the first argument (base_policy_data).
      merge(
        base_policy_data, # Start with the base policy's full data (defaults)
        {
          # Apply top-level overrides.
          # If policy_config_override.display_name is non-null, it wins. Otherwise, base_policy_data.display_name is kept.
          display_name = policy_config_override.display_name
          combiner     = policy_config_override.combiner
          enabled      = policy_config_override.enabled
          documentation = policy_config_override.documentation

          # Notification channels:
          # If 'notification_channels' is explicitly provided in project.yaml, use it.
          # Otherwise, take the base channels and apply the email channel ID replacement logic.
          notification_channels = try(
            policy_config_override.notification_channels, # Use override if present
            flatten([ # Otherwise, process base channels
              for channel_ref_template in try(base_policy_data.notification_channels, []) :
              channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
            ])
          )

          # Conditions: This requires iterating through base conditions and applying overrides individually.
          conditions = [
            for base_condition in try(base_policy_data.conditions, []) :
            merge(
              base_condition, # Start with the full base condition object
              {
                # Apply specific overrides within the 'condition_threshold' block.
                # Find the matching override for this specific base_condition by its display_name.
                # If an override exists for this condition (e.g., 'threshold_value', 'duration'), merge it onto
                # the base_condition.condition_threshold.
                condition_threshold = merge(
                  try(base_condition.condition_threshold, {}), # Start with base condition_threshold (or empty map if missing)
                  try(
                    # This creates a map of overrides keyed by display_name, then looks up the current base_condition's display_name.
                    # If found, it provides the override object (e.g., {display_name="...", threshold_value=5, duration="30s"}).
                    # Otherwise, it provides an empty map, so no changes are applied.
                    { for ov in policy_config_override.condition_overrides : ov.display_name => ov }[base_condition.display_name],
                    {}
                  )
                )
              }
            )
          ]
        }
      )
    )
  }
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
  mandatory_labels_keys = var.mandatory_labels_keys

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}