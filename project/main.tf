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

  # --- STEP 1: Merge raw overrides with base policy data for easier access ---
  _merged_policy_data = {
    # Convert the list 'var.monitoring_alert_policies' into a map for iteration.
    for policy_name, policy_config_override_raw in { for p in var.monitoring_alert_policies : p.name => p } : policy_name =>
      merge(
        policy_config_override_raw, # Start with the raw override config (from project.yaml)
        {
          # Add the base policy data under a special key '_base'.
          # This allows us to access default values if not overridden, within the merged object.
          _base = try(local._parsed_raw_policies_by_name[policy_name], {})
        }
      )
  }

  # --- STEP 2: Transform the merged data into the final policy objects for the module ---
  transformed_monitoring_alert_policies_for_child = {
    # Now, iterate over the pre-merged '_merged_policy_data'
    for policy_name, policy_data in local._merged_policy_data : policy_name => {
      # Construct the final policy object using the 'policy_data' composite.
      # For each attribute, try to get it from the override first (policy_data.attribute).
      # If not present in the override, fall back to the base data (policy_data._base.attribute).
      display_name  = try(policy_data.display_name, policy_data._base.display_name)
      combiner      = try(policy_data.combiner, policy_data._base.combiner)
      enabled       = try(policy_data.enabled, policy_data._base.enabled, true) # Default to true if not in override or base
      documentation = try(policy_data.documentation, policy_data._base.documentation, null)

      # Notification channels:
      # If 'notification_channels' is explicitly provided in project.yaml (policy_data.notification_channels), use it.
      # Otherwise, take the base channels (policy_data._base.notification_channels) and apply the email channel ID replacement logic.
      notification_channels = try(
        policy_data.notification_channels, # Use override if present
        flatten([
          for channel_ref_template in try(policy_data._base.notification_channels, []) : # Access from _base here
          channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
        ])
      )

      # Conditions: Iterate through base conditions and apply overrides individually.
      conditions = [
        for base_condition in try(policy_data._base.conditions, []) :
        # Find the specific override for this base_condition by its display_name
        condition_override_found = try(
          { for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name],
          {} # If no override for this specific condition, default to an empty map
        )

        # Merge the base_condition with its overrides.
        # This is a three-map merge: (base_condition, condition-level overrides, condition_threshold overrides)
        merge(
          base_condition, # Start with the full base condition definition
          {
            # Override condition's top-level attributes if they are present in the override.
            # Using try(..., null) ensures that if not present, it doesn't override base with null.
            display_name = try(condition_override_found.display_name, null)
          },
          {
            # Now, handle the nested condition_threshold block.
            # Merge the base condition_threshold with specific overrides from condition_override_found.
            condition_threshold = merge(
              try(base_condition.condition_threshold, {}), # Start with the base condition_threshold (or empty map)
              {
                # Only include 'duration' and 'threshold_value' in this merge if they exist in the override.
                # If they are null in condition_override_found, merge will keep the base value.
                duration        = try(condition_override_found.duration, null)
                threshold_value = try(condition_override_found.threshold_value, null)
                # Add any other condition_threshold specific fields you might override here.
              }
            )
          }
        )
      ]
    } # Close the map for each policy_name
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
  mandatory_labels_keys = keys(var.labels)

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}