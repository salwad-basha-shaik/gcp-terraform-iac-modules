resource "google_project" "new_project" {
  name       = var.project_name
  project_id = var.project_id
  #folder_id  = "${var.parent_type}/${var.parent_folder_id}"
  org_id    = var.use_organization ? var.org_id : null
  folder_id = var.use_organization ? null : "${var.parent_type}/${var.parent_folder_id}"
  billing_account     = var.billing_account
  labels     = merge(var.labels, { created_by = "iac_tool_ran_by_ccoe_team" })
}

resource "google_project_iam_binding" "my_binding" {
  project  = google_project.new_project.project_id
 for_each = var.role_bindings
 role    = each.value.role_name
 members = each.value.members
}

resource "google_project_service" "example" {
  for_each = var.services_to_enable
  
  project = google_project.new_project.project_id
  service = each.value
  disable_dependent_services = true
}

resource "google_service_account_iam_binding" "sa-account-iam" {
  count              = length(var.iam_bindings)
  service_account_id = var.service_account_id
  role               = var.iam_bindings[count.index].role
  members            = var.iam_bindings[count.index].members
}