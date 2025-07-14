resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  #folder_id  = "${var.parent_type}/${var.parent_folder_id}"
  org_id    = var.use_organization ? var.org_id : null
  folder_id = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account     = var.billing_account
  labels              = merge(var.labels, {
    project_id        = var.project_id
    environment       = var.environment
    application_name  = var.application_name
    platform          = var.platform
    created_by        = "iac_tool_ran_by_ccoe_team"
  })
}

resource "google_project_iam_binding" "project_binding" {
  project  = google_project.new_project.project_id
 for_each = var.role_bindings
 role    = each.value.role_name
 members = each.value.members
}