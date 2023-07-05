resource "google_project_iam_binding" "custom_role_binding" {
  project = var.project_id
  role    = "projects/${var.project_id}/roles/${var.custom_role}"

  members = var.members
}