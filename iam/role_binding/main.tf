resource "google_project_iam_binding" "custom_role_binding" {
  #project = var.project_id
  for_each = var.role_binding
  role    =  each.value.role_name

  members = each.value.members
}
