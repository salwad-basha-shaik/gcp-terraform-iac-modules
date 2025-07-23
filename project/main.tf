# Create Google Cloud Project 
resource "google_project" "new_project" {
  name            = var.project_name
  project_id      = var.project_id
  billing_account = var.billing_account
  labels          = var.labels
  auto_create_network = false

  org_id    = var.parent_type == "organizations" ? var.org_id : null
  folder_id = var.parent_type == "folders" ? var.parent_folder_id : null

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_project_service" "project_apis" {
  for_each           = toset(var.enable_services)
  project            = google_project.new_project.project_id
  service            = each.key
  disable_on_destroy = false

  depends_on = [google_project.new_project]
}