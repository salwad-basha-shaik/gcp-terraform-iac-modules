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
    # Convert the list 'var.monitoring_alert_policies' into a map for easier lookup by 'name'.
    for policy_name, policy_config_override in { for p in var.monitoring_alert_policies : p.name => p } : policy_name => {
      # Define base_policy_data as a local variable for this iteration.
      # If no base policy YAML exists for this name, default to an empty map.
      base_policy_data = try(local._parsed_raw_policies_by_name[policy_name], {})

      # Explicitly choose between override and base for each required field.
      # This ensures a non-null value is always provided for required fields,
      # prioritizing the override from project.yaml.
      display_name  = try(policy_config_override.display_name, base_policy_data.display_name)
      combiner      = try(policy_config_override.combiner, base_policy_data.combiner)
      enabled       = try(policy_config_override.enabled, base_policy_data.enabled, true) # Default to true if not in override or base
      documentation = try(policy_config_override.documentation, base_policy_data.documentation, null)

      # Notification channels:
      # If 'notification_channels' is explicitly provided in project.yaml, use it.
      # Otherwise, take the base channels and apply the email channel ID replacement logic.
      notification_channels = try(
        policy_config_override.notification_channels, # Use override if present
        flatten([
          for channel_ref_template in try(base_policy_data.notification_channels, []) :
          channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
        ])
      )

      # Conditions: This requires iterating through base conditions and applying overrides individually.
      conditions = [
        # Get conditions from base policy data (using try for safety if 'conditions' block is missing)
        for base_condition in try(base_policy_data.conditions, []) :
        merge(
          base_condition, # Start with the full base condition object
          {
            # Apply specific overrides within the 'condition_threshold' block.
            condition_threshold = merge(
              try(base_condition.condition_threshold, {}), # Start with base condition_threshold (or empty map if missing)
              try(
                # Find the specific override for this condition by its display_name.
                # Use try() around policy_config_override.condition_overrides to handle cases where 'condition_overrides'
                # might not be present at all in policy_config_override.
                { for ov in try(policy_config_override.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name],
                {}
              )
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
  mandatory_labels_keys = keys(var.labels) # Corrected this in the previous step

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}