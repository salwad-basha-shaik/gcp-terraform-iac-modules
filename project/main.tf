# modules/project/main.tf

# --------------------------------------------------------------
# Google Cloud Project Creation
# --------------------------------------------------------------
resource "google_project" "new_project" {
  name            = var.project_name
  project_id      = var.project_id
  # Use org_id if 'use_organization' is true, otherwise use folder_id logic
  org_id          = var.use_organization ? var.org_id : null
  # If not using organization, use folder_id derived from parent_type and parent_folder_id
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

  # Dynamically determine the list of notification channel IDs from the created resources
  all_email_notification_channel_ids = [
    for k, v in google_monitoring_notification_channel.email_notification_channels : v.id
  ]

  # --- NEW LOCALS FOR DYNAMIC MONITORING POLICY LOADING (within Terraform) ---
  # Define the path to your YAML policy definition files relative to this module.
  # From 'modules/project/' (path.module) go up one level (..) to 'modules/',
  # then down into 'monitoring_policy/gcp_monitoring_alert_policies/'.
  _policies_dir_path_tf = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"

  # Get all available policy filenames in the directory (e.g., "gce-instance-stopped-alert.yaml")
  _all_available_policy_filenames = fileset(local._policies_dir_path_tf, "*.yaml")

  # Filter filenames based on 'monitoring_alert_policies_to_include' variable (from project.yaml)
  # This matches the names in your project.yaml list to the actual file names.
  _selected_policy_filenames = [
    for filename in local._all_available_policy_filenames : filename
    if contains(var.monitoring_alert_policies_to_include, basename(filename, ".yaml"))
  ]

  # Read and parse the content of selected YAML files into a raw map
  _parsed_raw_policies = {
    for filename in local._selected_policy_filenames :
    basename(filename, ".yaml") => yamldecode(file("${local._policies_dir_path_tf}/${filename}"))
  }

  # --- TRANSFORMED POLICIES TO PASS TO THE ALERT POLICY MODULE ---
  # This section processes the raw parsed YAML into the final structure,
  # including replacing the {{EMAIL_CHANNEL_ID}} placeholder.
  # Source is now '_parsed_raw_policies' instead of 'var.monitoring_alert_policies'
  transformed_monitoring_alert_policies_for_child = {
    for policy_key, policy_value in local._parsed_raw_policies : policy_key => {
      display_name = policy_value.display_name
      combiner     = policy_value.combiner
      conditions   = policy_value.conditions
      documentation = try(policy_value.documentation, null) # Use try() for optional fields
      enabled       = try(policy_value.enabled, true)       # Default enabled to true if not specified

      # Replace the placeholder with the list of actual channel IDs from this module's resources
      notification_channels = flatten([
        for channel_ref_template in try(policy_value.notification_channels, []) :
        channel_ref_template == "{{EMAIL_CHANNEL_ID}}" ? local.all_email_notification_channel_ids : [channel_ref_template]
      ])
      # Add other fields as needed by your monitoring_policy module's variables.tf
      # e.g., user_labels = try(policy_value.user_labels, {})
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
  # Add dependencies to ensure project creation and linking complete first
  depends_on = [
    google_project.new_project
    # If you have separate resources for folder/org linking, add them here
    # e.g., google_folder_iam_member.folder_parent_link
    # e.g., google_project_organization_policy.organization_parent_link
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
  # The source path is relative to the 'project' module's directory.
  # Assuming 'monitoring_policy' is a sibling directory to 'project'
  source = "../monitoring_policy"

  project_id                = local.project_id
  # Pass the newly processed policies here
  monitoring_alert_policies = local.transformed_monitoring_alert_policies_for_child

  # Pass labels and mandatory_labels_keys directly from this module's inputs
  labels                = var.labels
  mandatory_labels_keys = var.mandatory_labels_keys

  # Ensure the monitoring API is enabled before creating policies.
  # This is crucial for the alert policy resource to work.
  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}