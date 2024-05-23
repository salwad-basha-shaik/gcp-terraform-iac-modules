resource "google_project_service" "example" {
  for_each = var.services_to_enable

  project = var.project_id
  service = each.value
}