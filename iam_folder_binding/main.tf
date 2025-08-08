<<<<<<< HEAD
resource "google_folder_iam_policy" "policy" {
=======
resource "google_project_iam_policy" "policy" {
>>>>>>> 53fcfe288be7932e74ce9fd0c96ae9bb34d4afdc
  project     = var.project_id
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