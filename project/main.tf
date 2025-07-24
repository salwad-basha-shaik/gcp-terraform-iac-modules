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
# Validation Checks
# --------------------------------------------------------------
module "label_validation" {
  source                  = "../validation"
  labels                  = var.labels
  project_name            = var.project_name
  required_project_prefix = var.required_project_prefix
  labels_yaml_path        = "${path.root}/config/policies/labels.yaml"
  
}