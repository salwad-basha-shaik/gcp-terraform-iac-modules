
resource "google_project_iam_policy" "policy" {
  project      = var.project_id
  policy_data = data.google_iam_policy.policy.policy_data
}

data "google_iam_policy" "policy" {
  dynamic "binding" {
    for_each = var.bindings
    content {
      role    = binding.value.role
      members = binding.value.members

      dynamic "condition" {
        for_each = try([binding.value.condition], [])
        content {
          title       = condition.value.title
          description = condition.value.description != null ? condition.value.description : null
          expression  = condition.value.expression
        }
      }
    }
  }
}