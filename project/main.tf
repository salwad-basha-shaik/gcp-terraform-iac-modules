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
    # policy_name is the key (e.g., "gce-instance-stopped-alert")
    # policy_config_override_raw is the override object from var.monitoring_alert_policies for that policy.
    for policy_name, policy_config_override_raw in { for p in var.monitoring_alert_policies : p.name => p } : policy_name => (
      # Create a composite 'policy_data' object for each iteration.
      # This object will contain both the raw overrides and the base policy data,
      # making all necessary information accessible within the current scope.
      policy_data = merge(
        policy_config_override_raw, # Start with the raw override config (from project.yaml)
        {
          # Add the base policy data under a special key '_base'.
          # This allows us to access default values if not overridden.
          _base = try(local._parsed_raw_policies_by_name[policy_name], {})
        }
      )

      # Now, construct the final policy object using the 'policy_data' composite.
      {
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
          # Get conditions from base policy data (using try for safety if 'conditions' block is missing)
          for base_condition in try(policy_data._base.conditions, []) : # Access from _base here
          merge(
            base_condition, # Start with the full base condition object
            {
              # Apply specific overrides within the 'condition_threshold' block.
              condition_threshold = merge(
                try(base_condition.condition_threshold, {}), # Start with base condition_threshold (or empty map if missing)
                try(
                  # Find the specific override for this condition by its display_name.
                  # Access condition_overrides from the policy_data (which includes raw overrides).
                  { for ov in try(policy_data.condition_overrides, []) : ov.display_name => ov }[base_condition.display_name],
                  {}
                )
              )
            }
          )
        ]
      }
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
  mandatory_labels_keys = keys(var.labels)

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}