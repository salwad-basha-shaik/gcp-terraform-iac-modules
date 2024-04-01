resource "google_organization_iam_custom_role" "org-custom-role" {
  count = var.target_level == "org" ? 1 : 0

  org_id      = var.target_id
  role_id     = var.role_id
  title       = var.custom_role_title
  description = var.custom_role_description
  permissions = var.custom_role_permissions
}

resource "google_organization_iam_member" "custom_role_member" {

  for_each = var.target_level == "org" ? toset(var.members) : []
  org_id   = var.target_id
  role     = "organizations/${var.target_id}/roles/${local.custom-role-output}"
  member   = each.key
}

resource "google_project_iam_custom_role" "custom_role" {
  count = var.target_level == "project" ? 1 : 0
  role_id        = var.custom_role_id
  title          = var.custom_role_title
  description    = var.custom_role_description
  permissions    = var.custom_role_permissions
}
