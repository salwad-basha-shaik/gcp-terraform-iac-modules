resource "google_organization_iam_custom_role" "custom_role" {
  count = var.org_id == "" ? 0 : 1
  org_id      = var.org_id
  role_id     = var.custom_role_id
  title       = var.custom_role_title
  description = var.custom_role_description
  permissions = var.custom_role_permissions
}

resource "google_project_iam_custom_role" "custom_role" {
  count = var.project_id == "" ? 0 : 1
  role_id        = var.custom_role_id
  title          = var.custom_role_title
  description    = var.custom_role_description
  permissions    = var.custom_role_permissions
}
