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
  # Iterate over the list of policies from project.yaml (which now includes overrides)
  transformed_monitoring_alert_policies_for_child = {
    # First, convert the list 'var.monitoring_alert_policies' into a map for easier lookup by 'name'.
    # This also prepares 'policy_name' (the key) and 'policy_config' (the override object).
    for policy_name, policy_config in { for p in var.monitoring_alert_policies : p.name => p } : policy_name => (
      # Retrieve the base policy data directly using the policy_name.
      # Use try() to gracefully handle cases where a policy name from project.yaml might not
      # have a corresponding .yaml file, defaulting to an empty map {}.
      # This ensures _base_policy_data is a value, not an assignment within the final map.
      merge(
        # Start with the full base policy data (or an empty map if not found)
        try(local._parsed_raw_policies_by_name[policy_name], {}),
        # Then, apply overrides from 'policy_config' (from project.yaml)
        {
          # Top-level fields: override if policy_config has them, otherwise keep base.
          # We explicitly use 'try' for each field, always checking policy_config first,
          # then the base data, then a default where applicable.
          display_name = try(policy_config.display_name, try(local._parsed_raw_policies_by_name[policy_name].display_name, null))
          combiner     = try(policy_config.combiner, try(local._parsed_raw_policies_by_name[policy_name].combiner, null))
          enabled      = try(policy_config.enabled, try(local._parsed_raw_policies_by_name[policy_name].enabled, true), true) # Default to true if neither override nor base specifies it

          documentation = try(policy_config.documentation, try(local._parsed_raw_policies_by_name[policy_name].documentation, null)) # Override or base, then null

          # Notification channels: Replace placeholder using base policy's channels
          # (Overrides for channels are not directly handled here, assuming they are always {{EMAIL_CHANNEL_ID}})
          notification_channels = flatten([
            for channel_ref_template in try(local._parsed_raw_policies_by_name[policy_name].notification_channels, []) :
            channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
          ])

          # Conditions: This is the most complex part for deep merging.
          # Iterate over the base conditions, and for each, apply matching overrides.
          conditions = [
            for base_condition in try(local._parsed_raw_policies_by_name[policy_name].conditions, []) :
            merge(
              base_condition, # Start with the full base condition object
              { # Apply specific overrides within the 'condition_threshold' block
                condition_threshold = merge(
                  try(base_condition.condition_threshold, {}), # Start with base 'condition_threshold' (or empty map if not exists)
                  # Find if there's a matching override for this specific condition by 'display_name'.
                  # If found, use its fields for merging. Otherwise, merge an empty map.
                  try(
                    { for ov in policy_config.condition_overrides : ov.display_name => ov }[base_condition.display_name],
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