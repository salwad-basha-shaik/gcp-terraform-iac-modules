
resource "google_service_account_iam_binding" "sa-account-iam" {
  count              = length(var.iam_bindings)
  service_account_id = var.iam_bindings[count.index].service_account_id
  role               = var.iam_bindings[count.index].role
  members            = var.iam_bindings[count.index].members
}