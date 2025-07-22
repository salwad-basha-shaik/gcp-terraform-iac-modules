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

      notification_channels = try(
        policy_data.notification_channels, # Use override if present
        flatten([
          for channel_ref_template in try(policy_data._base.notification_channels, []) :
          channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
        ])
      )

      # Conditions: This block is fully refactored for robustness, repeating the lookup.
      conditions = [
        for base_condition in try(policy_data._base.conditions, []) :
        # The entire object below is the single result_expression for the list comprehension.
        {
          # Top-level condition attributes
          display_name = try(
            (try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})).display_name,
            base_condition.display_name
          )
          name         = try(base_condition.name, null) # 'name' is often output-only or dynamic. Pass through if from base.

          # Handle the nested 'condition_threshold' block.
          condition_threshold = {
            comparison      = try(
              (try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})).comparison,
              try(base_condition.condition_threshold.comparison, null)
            )
            duration        = try(
              (try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})).duration,
              try(base_condition.condition_threshold.duration, null)
            )
            # Corrected attribute name: 'filter' from YAML/base becomes 'filter_template' for the module.
            filter_template = try(
              (try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})).filter, # Source is still 'filter'
              try(base_condition.condition_threshold.filter, null) # Source is still 'filter'
            )
            # Corrected attribute name: 'threshold_value' from YAML/base becomes 'threshold' for the module.
            threshold       = try(
              (try({ for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name], {})).threshold_value, # Source is still 'threshold_value'
              try(base_condition.condition_threshold.threshold_value, null) # Source is still 'threshold_value'
            )

            # Aggregations: Assuming these are not directly overridden in project.yaml.
            aggregations = try(base_condition.condition_threshold.aggregations, [])
          }
        }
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