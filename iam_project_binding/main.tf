resource "google_project_iam_policy" "policy" {
  project     = var.project_id
  policy_data = data.google_iam_policy.policy.policy_data
}

data "google_iam_policy" "policy" {
  dynamic "binding" {
    for_each = var.bindings
    content {
      role    = binding.value.role
      members = binding.value.members

      dynamic "condition" {
        for_each = binding.value.condition != null ? [binding.value.condition] : []
        content {
          title       = condition.value.title
          description = condition.value.description
          expression  = condition.value.expression
        }
      }
    }
  }

  dynamic "audit_config" {
    for_each = var.audit_configs
    content {
      service = audit_config.value.service

      dynamic "audit_log_config" {
        for_each = audit_config.value.audit_log_configs
        content {
          log_type          = audit_log_config.value.log_type
          exempted_members  = lookup(audit_log_config.value, "exempted_members", null)
        }
      }
    }
  }
}