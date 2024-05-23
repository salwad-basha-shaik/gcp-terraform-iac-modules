resource "google_project_service" "example" {
  for_each = var.services_to_enable

  project = "your-project-id"
  service = each.value
}