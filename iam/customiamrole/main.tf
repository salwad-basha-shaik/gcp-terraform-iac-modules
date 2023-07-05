resource "google_project_iam_custom_role" "custom_role1" {
  role_id        = var.custom_role_id
  title          = var.custom_role_title
  description    = var.custom_role_description
  permissions    = var.custom_role_permissions
}