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
  # Directory containing all policy YAML files
  policy_dir = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"

  # List of all available policy YAML files (without .yaml)
  all_policy_filenames = [
    for f in fileset(local.policy_dir, "*.yaml") :
      trimsuffix(basename(f), ".yaml")
  ]

  # List of policies requested in project.yaml
  requested_policy_names = [ for p in var.monitoring_alert_policies : p.name ]

  # List of policy names that exist in both project.yaml and the folder
  matched_policy_names = [
    for name in local.requested_policy_names :
      name
    if contains(local.all_policy_filenames, name)
  ]

  # Build a map: key=policy name, value=decoded yaml object
  matched_policy_map = {
    for name in local.matched_policy_names :
      name => yamldecode(file("${local.policy_dir}/${name}.yaml"))
  }

  # Transform documentation field to always be a string
  matched_policy_map_strict = {
    for k, v in local.matched_policy_map :
      k => merge(
        v,
        {
          documentation = (
            can(tostring(v.documentation)) && type(v.documentation) == string ? v.documentation :
            can(v.documentation.content) && type(v.documentation.content) == string ? v.documentation.content :
            can(v.documentation[0].content) && type(v.documentation[0].content) == string ? v.documentation[0].content :
            can(v.documentation[0]) && type(v.documentation[0]) == string ? v.documentation[0] :
            ""
          )
        }
      )
  }
}

# --------------------------------------------------------------
# Call the Google Cloud Monitoring Alert Policy Module
# --------------------------------------------------------------
module "apply_policies" {
  source                    = "../monitoring_policy"
  project_id                = google_project.new_project.project_id
  monitoring_alert_policies = local.matched_policy_map_strict
  labels                    = var.labels
  mandatory_labels_keys     = keys(var.labels)
  # Add other variables as required by your module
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