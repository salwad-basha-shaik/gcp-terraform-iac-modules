resource "google_project_service" "example" {
  for_each = var.services_to_enable

  project = var.project_id
  service = each.value
  disable_dependent_services = true
}