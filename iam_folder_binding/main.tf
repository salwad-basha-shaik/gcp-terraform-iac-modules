resource "google_folder_iam_policy" "policy" {
  folder      = "${var.parent_type}/${var.folder_id}"
  policy_data = data.google_iam_policy.policy.policy_data
}

data "google_iam_policy" "policy" {
  dynamic "binding" {
    for_each = var.bindings
    content {
      role    = binding.value.role
      members = binding.value.members
    }
  }
}

