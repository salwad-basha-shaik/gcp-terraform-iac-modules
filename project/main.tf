# Common Validations
module "common_validation" {
  source       = "../common/"  
  labels       = var.labels
  platform = var.platform
  environment   = var.environment
}

# Create Google Cloud Project 
resource "google_project" "project" {
  name                 = var.project_name
  project_id           = var.project_id
  folder_id            = "${var.parent_type}/${var.parent_folder_id}"
  org_id               = var.org_id
  billing_account      = var.billing_account
  auto_create_network  = false
  labels               = var.labels

  lifecycle {
    prevent_destroy = false
  }
}

resource "google_project_service" "service" {
  for_each           = toset(var.api-services)
  project            = var.project_id
  service            = each.key
  disable_on_destroy = false
  depends_on         = [google_project.project]
}
