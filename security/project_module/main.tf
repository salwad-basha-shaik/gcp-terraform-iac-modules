resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  folder_id  = "${var.parent_type}/${var.parent_folder_id}"
#  org_id     = var.organization_id
  labels = {
    environment = var.environment
    purpose     = var.purpose
  }
}


resource "google_project_iam_binding" "my_binding" {
  project  = google_project.new_project.project_id
 for_each = var.role_bindings
 role    = each.value.role_name
 members = each.value.members
}