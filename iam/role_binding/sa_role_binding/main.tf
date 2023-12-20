
resource "google_service_account_iam_binding" "service_account_iam_binding" {
  service_account_id = var.service_account_id
  count              = length(var.roles)

  role    = var.roles[count.index]
  members = var.members
}
