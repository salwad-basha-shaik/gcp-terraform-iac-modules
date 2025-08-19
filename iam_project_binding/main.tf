resource "google_project_iam_policy" "policy" {
  project     = var.project_id
  policy_data = data.google_iam_policy.policy.policy_data
}

data "google_iam_policy" "policy" {
  # Dynamically create bindings from variable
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

  # Static audit_config blocks
  audit_config {
    service = "allServices"
    audit_log_config {
      log_type = "DATA_READ"
    }
    audit_log_config {
      log_type = "DATA_WRITE"
    }
  }

  audit_config {
    service = "iam.googleapis.com"
    audit_log_config {
      log_type = "ADMIN_READ"
    }
    audit_log_config {
      log_type = "DATA_WRITE"
    }
  }
}