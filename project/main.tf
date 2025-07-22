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

  # --- Policy Loading: No change here, still loads all base policies from files ---
  _policies_dir_path_tf = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"
  _all_available_policy_filenames = fileset(local._policies_dir_path_tf, "*.yaml")

  # _parsed_raw_policies now contains a map of all base policy definitions from your YAML files
  _parsed_raw_policies = {
    for filename in local._all_available_policy_filenames :
    trimsuffix(basename(filename), ".yaml") => yamldecode(file("${local._policies_dir_path_tf}/${filename}"))
  }


  # --- TRANSFORMED POLICIES TO PASS TO THE ALERT POLICY MODULE (WITH OVERRIDES) ---
  # Iterate over the list of policies from project.yaml (which now includes overrides)
  transformed_monitoring_alert_policies_for_child = {
    for policy_config in var.monitoring_alert_policies : policy_config.name => {
      # Get the base policy definition from the parsed YAML files
      base_policy = local._parsed_raw_policies[policy_config.name]

      # Apply top-level overrides (e.g., 'enabled')
      # If 'enabled' is present in project.yaml, use it. Otherwise, use base_policy's enabled, or default to true.
      display_name          = try(policy_config.display_name, local.base_policy.display_name)
      combiner              = try(policy_config.combiner, local.base_policy.combiner)
      enabled               = try(policy_config.enabled, local.base_policy.enabled, true) # Default to true if not in base or override

      documentation         = try(local.base_policy.documentation, null) # Typically no override here

      # Process notification channels, replacing placeholder
      notification_channels = flatten([
        for channel_ref_template in try(local.base_policy.notification_channels, []) :
        channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
      ])

      # Process conditions, applying condition-specific overrides
      conditions = [
        for base_condition in local.base_policy.conditions :
        # Find if there's an override for this specific condition (matching by display_name)
        # If no override found, 'local_condition_override' will be an empty map
        merge(
          base_condition, # Start with the full base condition
          { # Merge properties of the condition_threshold specifically
            condition_threshold = merge(
              base_condition.condition_threshold, # Base condition_threshold
              try(
                { for ov in policy_config.condition_overrides : ov.display_name => ov }[base_condition.display_name],
                {} # If no override found, merge an empty map
              )
            )
          }
        )
      ]
      
      # Add other top-level fields from base_policy if they exist and no direct override is given
      # user_labels = try(policy_config.user_labels, local.base_policy.user_labels, {})
    }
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