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
# Locals: Load and merge policies by name
# --------------------------------------------------------------
locals {
  # Directory containing all policy YAML files
  _policies_dir_path_tf           = "${path.module}/../monitoring_policy/gcp_monitoring_alert_policies"
  _all_available_policy_filenames = fileset(local._policies_dir_path_tf, "*.yaml")
  _available_policy_names         = [trimsuffix(basename(f), ".yaml") for f in local._all_available_policy_filenames]

  # Parse each YAML file, indexed by policy name (without .yaml)
  _parsed_raw_policies_by_name = {
    for filename in local._all_available_policy_filenames :
      trimsuffix(basename(filename), ".yaml") => yamldecode(file("${local._policies_dir_path_tf}/${filename}"))
  }

  # Merge user overrides (from var.monitoring_alert_policies) ONLY if a matching template exists
  monitoring_alert_policies_merged = [
    merge(
      local._parsed_raw_policies_by_name[ap.name],  # base template
      ap                                            # user overrides
    )
    for ap in var.monitoring_alert_policies
    : contains(local._available_policy_names, ap.name)
  ]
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
  monitoring_alert_policies = local.monitoring_alert_policies_merged

  labels                = var.labels
  mandatory_labels_keys = keys(var.labels)

  depends_on = [
    google_project_service.project_apis["monitoring.googleapis.com"]
  ]
}