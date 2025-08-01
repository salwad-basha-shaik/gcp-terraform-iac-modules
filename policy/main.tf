locals {
  policy_parent = var.policy_scope == "organization" ? "organizations/${var.org_id}" :
                  var.policy_scope == "folder" ? "folders/${var.folder_id}" :
                  "projects/${var.project_id}"

  constraint_name = var.constraint
}

resource "google_org_policy_policy" "policy" {
  name   = "${local.policy_parent}/policies/${local.constraint_name}"
  parent = local.policy_parent

  spec {
    rules {
      values {
        allowed_values = var.allowed_values
        denied_values  = var.denied_values
      }
      enforce    = var.enforce
      allow_all  = var.allow_all
      deny_all   = var.deny_all
    }
    etag                 = var.etag
    inherit_from_parent  = var.inherit_from_parent
    reset                = var.reset
  }
}
