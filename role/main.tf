locals {
  excluded_permissions = concat(data.google_iam_testable_permissions.unsupported_permissions.permissions[*].name, var.excluded_permissions)
  included_permissions = concat(flatten(values(data.google_iam_role.role_permissions)[*].included_permissions), var.permissions)
  permissions          = [for permission in local.included_permissions : permission if ! contains(local.excluded_permissions, permission)]
  custom_role_id   = (var.parent_type == "project") ? google_project_iam_custom_role.project-custom-role[0].role_id : google_organization_iam_custom_role.org-custom-role[0].role_id
}

data "google_iam_role" "role_permissions" {
  for_each = toset(var.roles)
  name     = each.value
}

data "google_iam_testable_permissions" "unsupported_permissions" {
  full_resource_name   = var.parent_type == "org" ? "//cloudresourcemanager.googleapis.com/organizations/${var.parent_id}" : "//cloudresourcemanager.googleapis.com/projects/${var.parent_id}"
  stages               = ["GA", "ALPHA", "BETA"]
  custom_support_level = "NOT_SUPPORTED"
}

resource "google_organization_iam_custom_role" "org-custom-role" {
  count = var.parent_type == "org" ? 1 : 0

  org_id      = var.parent_id
  role_id     = var.role_id
  title       = var.role_name == "" ? var.role_id : var.role_name
  description = var.description
  permissions = local.permissions
  lifecycle {
    ignore_changes = [stage]
  }
}

resource "google_project_iam_custom_role" "project-custom-role" {
  count = var.parent_type == "project" ? 1 : 0

  project     = var.parent_id
  role_id     = var.role_id
  title       = var.role_name == "" ? var.role_id : var.role_name
  description = var.description
  permissions = local.permissions
  lifecycle {
    ignore_changes = [stage, description]
  }
}
