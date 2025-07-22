# Create Google Cloud Project 
resource "google_project" "new_project" {
  name            = var.project_name
  project_id      = var.project_id
  org_id          = var.use_organization ? var.org_id : null
  folder_id       = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account = var.billing_account
  labels = merge(var.labels, {
    environment     = var.environment
  })
}

# Enable Google Cloud APIs for the Project
resource "google_project_service" "project_apis" {
  for_each = toset(var.enable_services)
  project = var.project_id
  service = each.key
  disable_on_destroy = false
}